const { randomInt } = require('node:crypto');

const Customer = require('../models/Customer');
const { ApiError } = require('../errors');

const ACCOUNT_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const ACCOUNT_NUMBER_ATTEMPTS = 5;

function generateAccountNumber(randomInteger = randomInt) {
  let suffix = '';
  for (let index = 0; index < 6; index += 1) {
    suffix += ACCOUNT_ALPHABET[randomInteger(0, ACCOUNT_ALPHABET.length)];
  }
  return `AGR-CUS-${suffix}`;
}

function normalizeVerifiedPhoneNumber(phoneNumber) {
  if (typeof phoneNumber !== 'string' || !/^\+91[6-9]\d{9}$/.test(phoneNumber)) {
    throw new ApiError(
      401,
      'verified_indian_phone_required',
      'A verified Indian mobile number is required.',
    );
  }
  return phoneNumber;
}

function hasDuplicateField(error, field) {
  return error?.code === 11000 && Boolean(error.keyPattern?.[field]);
}

function isProfileComplete(customer) {
  return (
    customer.profileComplete === true &&
    ['name', 'address', 'state', 'district', 'location', 'pinCode'].every(
      (field) => Boolean(customer[field]?.trim()),
    )
  );
}

async function updateVerifiedPhoneNumber(customer, phoneNumber) {
  if (customer.phoneNumber === phoneNumber) return customer;
  customer.phoneNumber = phoneNumber;
  try {
    await customer.save();
  } catch (error) {
    if (hasDuplicateField(error, 'phoneNumber')) {
      throw new ApiError(
        409,
        'phone_number_in_use',
        'This verified mobile number is already linked to another account.',
      );
    }
    throw error;
  }
  return customer;
}

async function relinkCustomerByVerifiedPhone({
  firebaseUid,
  phoneNumber,
  CustomerModel,
}) {
  const existing = await CustomerModel.findOne({ phoneNumber });
  if (!existing) return null;
  if (existing.firebaseUid === firebaseUid) {
    return { customer: existing, isNewCustomer: false };
  }

  try {
    const customer = await CustomerModel.findOneAndUpdate(
      {
        _id: existing._id,
        firebaseUid: existing.firebaseUid,
        phoneNumber,
      },
      { $set: { firebaseUid } },
      { returnDocument: 'after', runValidators: true },
    );
    if (customer) return { customer, isNewCustomer: false };
  } catch (error) {
    if (!hasDuplicateField(error, 'firebaseUid')) throw error;
    const customer = await CustomerModel.findOne({ firebaseUid });
    if (customer?.phoneNumber === phoneNumber) {
      return { customer, isNewCustomer: false };
    }
    throw new ApiError(
      409,
      'customer_identity_conflict',
      'This sign-in is already linked to a different customer profile.',
    );
  }

  const customer = await CustomerModel.findOne({ firebaseUid });
  if (customer?.phoneNumber === phoneNumber) {
    return { customer, isNewCustomer: false };
  }
  throw new ApiError(
    409,
    'phone_number_in_use',
    'This verified mobile number is already linked to another account.',
  );
}

function validateCustomerProfileInput(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, 'invalid_profile', 'Customer profile is required.');
  }

  const requiredText = (field, maxLength) => {
    const value = body[field];
    if (typeof value !== 'string') {
      throw new ApiError(400, 'invalid_profile', `${field} is required.`);
    }
    const trimmed = value.trim();
    if (!trimmed || trimmed.length > maxLength) {
      throw new ApiError(
        400,
        'invalid_profile',
        `${field} must be between 1 and ${maxLength} characters.`,
      );
    }
    return trimmed;
  };

  const emailValue = body.email;
  if (emailValue !== undefined && typeof emailValue !== 'string') {
    throw new ApiError(400, 'invalid_email', 'Email address is invalid.');
  }
  const email = (emailValue || '').trim();
  if (
    email.length > 254 ||
    (email !== '' && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
  ) {
    throw new ApiError(400, 'invalid_email', 'Enter a valid email address.');
  }

  const pinCode = requiredText('pinCode', 6);
  if (!/^\d{6}$/.test(pinCode)) {
    throw new ApiError(
      400,
      'invalid_pin_code',
      'PIN code must contain exactly six digits.',
    );
  }

  return {
    name: requiredText('name', 100),
    email,
    address: requiredText('address', 300),
    state: requiredText('state', 100),
    district: requiredText('district', 100),
    location: requiredText('location', 150),
    pinCode,
    profileComplete: true,
  };
}

async function findOrCreateCustomer({
  firebaseUid,
  phoneNumber,
  CustomerModel = Customer,
  accountNumberFactory = generateAccountNumber,
}) {
  const existing = await CustomerModel.findOne({ firebaseUid });
  if (existing) {
    return {
      customer: await updateVerifiedPhoneNumber(existing, phoneNumber),
      isNewCustomer: false,
    };
  }

  const linkedCustomer = await relinkCustomerByVerifiedPhone({
    firebaseUid,
    phoneNumber,
    CustomerModel,
  });
  if (linkedCustomer) return linkedCustomer;

  for (let attempt = 0; attempt < ACCOUNT_NUMBER_ATTEMPTS; attempt += 1) {
    try {
      return {
        customer: await CustomerModel.create({
          firebaseUid,
          accountNumber: accountNumberFactory(),
          phoneNumber,
          role: 'customer',
          isVerified: true,
          accountStatus: 'active',
        }),
        isNewCustomer: true,
      };
    } catch (error) {
      if (hasDuplicateField(error, 'accountNumber')) {
        continue;
      }
      const firebaseUidCollision = hasDuplicateField(error, 'firebaseUid');
      const phoneNumberCollision = hasDuplicateField(error, 'phoneNumber');
      if (firebaseUidCollision || phoneNumberCollision) {
        const concurrentCustomer = await CustomerModel.findOne({ firebaseUid });
        if (concurrentCustomer) {
          return {
            customer: await updateVerifiedPhoneNumber(
              concurrentCustomer,
              phoneNumber,
            ),
            isNewCustomer: false,
          };
        }
        if (phoneNumberCollision) {
          const linkedCustomer = await relinkCustomerByVerifiedPhone({
            firebaseUid,
            phoneNumber,
            CustomerModel,
          });
          if (linkedCustomer) return linkedCustomer;
          throw new ApiError(
            409,
            'phone_number_in_use',
            'This verified mobile number is already linked to another account.',
          );
        }
      }
      throw error;
    }
  }

  throw new ApiError(
    503,
    'account_number_unavailable',
    'An account number could not be allocated. Please retry.',
  );
}

module.exports = {
  findOrCreateCustomer,
  generateAccountNumber,
  isProfileComplete,
  normalizeVerifiedPhoneNumber,
  validateCustomerProfileInput,
};
