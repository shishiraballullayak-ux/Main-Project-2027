const assert = require('node:assert/strict');
const test = require('node:test');

const {
  findOrCreateCustomer,
  generateAccountNumber,
  isProfileComplete,
  normalizeVerifiedPhoneNumber,
  validateCustomerProfileInput,
} = require('../services/customerAccountService');

const identity = {
  firebaseUid: 'firebase-user-1',
  phoneNumber: '+919876543210',
};

test('generates six-character AgriHire customer account numbers', () => {
  const accountNumber = generateAccountNumber(() => 0);

  assert.match(accountNumber, /^AGR-CUS-[A-Z0-9]{6}$/);
  assert.equal(accountNumber, 'AGR-CUS-AAAAAA');
});

test('accepts only verified Indian E.164 mobile numbers', () => {
  assert.equal(
    normalizeVerifiedPhoneNumber(identity.phoneNumber),
    identity.phoneNumber,
  );
  assert.throws(
    () => normalizeVerifiedPhoneNumber('9876543210'),
    { code: 'verified_indian_phone_required' },
  );
});

test('retries account-number collisions before creating the customer', async () => {
  const generated = ['AGR-CUS-AAAAAA', 'AGR-CUS-BBBBBB'];
  const created = [];
  const CustomerModel = {
    findOne: async () => null,
    create: async (customer) => {
      created.push(customer);
      if (created.length === 1) {
        const error = new Error('duplicate account number');
        error.code = 11000;
        error.keyPattern = { accountNumber: 1 };
        throw error;
      }
      return customer;
    },
  };

  const result = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
    accountNumberFactory: () => generated.shift(),
  });

  assert.equal(result.customer.accountNumber, 'AGR-CUS-BBBBBB');
  assert.equal(result.isNewCustomer, true);
  assert.equal(created.length, 2);
  assert.equal(result.customer.role, 'customer');
  assert.equal(result.customer.isVerified, true);
});

test('returns the existing account unchanged on repeat authentication', async () => {
  const existing = {
    ...identity,
    accountNumber: 'AGR-CUS-7K29P4',
    accountStatus: 'active',
  };
  const CustomerModel = {
    findOne: async () => existing,
    create: async () => assert.fail('must not create a duplicate account'),
  };

  const result = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
    accountNumberFactory: () => assert.fail('must not generate a new number'),
  });

  assert.equal(result.customer.accountNumber, 'AGR-CUS-7K29P4');
  assert.equal(result.isNewCustomer, false);
});

test('relinks an existing profile only when its verified phone matches', async () => {
  const existing = {
    _id: 'customer-document-id',
    firebaseUid: 'previous-firebase-user',
    phoneNumber: identity.phoneNumber,
    name: 'Existing customer',
  };
  let updatedFilter;
  let updatedValues;
  let updateOptions;
  const CustomerModel = {
    findOne: async (filter) => {
      if (filter.firebaseUid === identity.firebaseUid) return null;
      if (filter.phoneNumber === identity.phoneNumber) return existing;
      return null;
    },
    findOneAndUpdate: async (filter, updates, options) => {
      updatedFilter = filter;
      updatedValues = updates;
      updateOptions = options;
      return { ...existing, firebaseUid: identity.firebaseUid };
    },
    create: async () => assert.fail('must reuse the existing phone profile'),
  };

  const result = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
  });

  assert.deepEqual(updatedFilter, {
    _id: existing._id,
    firebaseUid: 'previous-firebase-user',
    phoneNumber: identity.phoneNumber,
  });
  assert.deepEqual(updatedValues, {
    $set: { firebaseUid: identity.firebaseUid },
  });
  assert.deepEqual(updateOptions, {
    returnDocument: 'after',
    runValidators: true,
  });
  assert.equal(result.customer.firebaseUid, identity.firebaseUid);
  assert.equal(result.customer.name, 'Existing customer');
  assert.equal(result.isNewCustomer, false);
});

test('rejects a phone number already owned by a different Firebase UID', async () => {
  const CustomerModel = {
    findOne: async () => null,
    create: async () => {
      const error = new Error('duplicate phone');
      error.code = 11000;
      error.keyPattern = { phoneNumber: 1 };
      throw error;
    },
  };

  await assert.rejects(
    () => findOrCreateCustomer({ ...identity, CustomerModel }),
    { statusCode: 409, code: 'phone_number_in_use' },
  );
});

test('returns the account created by a concurrent sign-in with the same UID', async () => {
  const existing = {
    ...identity,
    accountNumber: 'AGR-CUS-7K29P4',
    accountStatus: 'active',
  };
  let lookups = 0;
  const CustomerModel = {
    findOne: async () => {
      lookups += 1;
      return lookups === 1 ? null : existing;
    },
    create: async () => {
      const error = new Error('duplicate phone');
      error.code = 11000;
      error.keyPattern = { phoneNumber: 1 };
      throw error;
    },
  };

  const result = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
  });

  assert.equal(result.customer, existing);
  assert.equal(result.isNewCustomer, false);
  assert.equal(result.customer.accountNumber, 'AGR-CUS-7K29P4');
});

test('requires a valid profile including a six-digit PIN code', () => {
  const profile = validateCustomerProfileInput({
    name: '  Ananya Rao ',
    email: '',
    address: '  12 Lake Road ',
    state: 'Kerala',
    district: 'Ernakulam',
    location: 'Kochi',
    pinCode: '682001',
    phoneNumber: '+910000000000',
  });

  assert.equal(profile.name, 'Ananya Rao');
  assert.equal(profile.email, '');
  assert.equal(profile.pinCode, '682001');
  assert.equal(profile.profileComplete, true);
  assert.throws(
    () =>
      validateCustomerProfileInput({
        ...profile,
        pinCode: '68x001',
      }),
    { code: 'invalid_pin_code' },
  );
  assert.equal('phoneNumber' in profile, false);
});

test('validates optional email only when provided', () => {
  assert.equal(
    validateCustomerProfileInput({
      name: 'Ananya Rao',
      address: '12 Lake Road',
      state: 'Kerala',
      district: 'Ernakulam',
      location: 'Kochi',
      pinCode: '682001',
    }).email,
    '',
  );
  assert.throws(
    () =>
      validateCustomerProfileInput({
        name: 'Ananya Rao',
        email: 'not-an-email',
        address: '12 Lake Road',
        state: 'Kerala',
        district: 'Ernakulam',
        location: 'Kochi',
        pinCode: '682001',
      }),
    { code: 'invalid_email' },
  );
});

test('profile completion requires the stored completion flag and all fields', () => {
  const fields = {
    name: 'Ananya Rao',
    address: '12 Lake Road',
    state: 'Kerala',
    district: 'Ernakulam',
    location: 'Kochi',
    pinCode: '682001',
  };

  assert.equal(isProfileComplete({ ...fields, profileComplete: true }), true);
  assert.equal(isProfileComplete({ ...fields, profileComplete: false }), false);
  assert.equal(
    isProfileComplete({ ...fields, profileComplete: true, pinCode: '' }),
    false,
  );
});
