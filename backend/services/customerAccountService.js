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
  return ['name', 'address', 'state', 'district', 'location'].every((field) =>
    Boolean(customer[field]?.trim()),
  );
}

async function findOrCreateCustomer({
  firebaseUid,
  phoneNumber,
  CustomerModel = Customer,
  accountNumberFactory = generateAccountNumber,
}) {
  const existing = await CustomerModel.findOne({ firebaseUid });
  if (existing) {
    if (existing.phoneNumber !== phoneNumber) {
      existing.phoneNumber = phoneNumber;
      try {
        await existing.save();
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
    }
    return existing;
  }

  for (let attempt = 0; attempt < ACCOUNT_NUMBER_ATTEMPTS; attempt += 1) {
    try {
      return await CustomerModel.create({
        firebaseUid,
        accountNumber: accountNumberFactory(),
        phoneNumber,
        role: 'customer',
        isVerified: true,
        accountStatus: 'active',
      });
    } catch (error) {
      if (hasDuplicateField(error, 'accountNumber')) {
        continue;
      }
      if (
        hasDuplicateField(error, 'firebaseUid') ||
        hasDuplicateField(error, 'phoneNumber')
      ) {
        const concurrentCustomer = await CustomerModel.findOne({ firebaseUid });
        if (concurrentCustomer) return concurrentCustomer;
      }
      if (hasDuplicateField(error, 'phoneNumber')) {
        throw new ApiError(
          409,
          'phone_number_in_use',
          'This verified mobile number is already linked to another account.',
        );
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
};
