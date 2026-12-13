const assert = require('node:assert/strict');
const test = require('node:test');

const {
  findOrCreateCustomer,
  generateAccountNumber,
  normalizeVerifiedPhoneNumber,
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

  const customer = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
    accountNumberFactory: () => generated.shift(),
  });

  assert.equal(customer.accountNumber, 'AGR-CUS-BBBBBB');
  assert.equal(created.length, 2);
  assert.equal(customer.role, 'customer');
  assert.equal(customer.isVerified, true);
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

  const customer = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
    accountNumberFactory: () => assert.fail('must not generate a new number'),
  });

  assert.equal(customer.accountNumber, 'AGR-CUS-7K29P4');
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

  const customer = await findOrCreateCustomer({
    ...identity,
    CustomerModel,
  });

  assert.equal(customer, existing);
  assert.equal(customer.accountNumber, 'AGR-CUS-7K29P4');
});
