const assert = require('node:assert/strict');
const test = require('node:test');

const auth = require('../middleware/firebaseCustomerAuth');
const Worker = require('../models/WorkerApplication');
const StateSettings = require('../models/StateSettings');
StateSettings.findById = () => ({
  lean: async () => ({ enabled: ['Karnataka'] }),
});
let identity = { uid: 'uid-1', phoneNumber: '+919876543210' };
auth.requireFirebaseCustomer = (req, res, next) => {
  req.firebaseCustomer = identity;
  next();
};
const app = require('../app');
const { verificationDates } = require('../services/slotService');

function worker(overrides = {}) {
  return {
    _id: 'worker-1',
    applicationNumber: 'AGR-WRK-ABCDEF',
    name: 'Ravi',
    phoneNumber: '+919876543210',
    firebaseUid: 'uid-1',
    email: '',
    age: 30,
    state: 'Karnataka',
    district: 'Udupi',
    workTypes: ['Harvesting'],
    verificationDate: '2027-01-01',
    slotNumber: 1,
    status: 'APPROVED',
    availableDates: [],
    async save() {},
    ...overrides,
  };
}

async function request(path, method = 'POST', body) {
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  try {
    const response = await fetch(`http://127.0.0.1:${server.address().port}/api/worker/${path}`, {
      method,
      headers: { 'content-type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    return { status: response.status, body: await response.json() };
  } finally {
    server.close();
  }
}

test('links an approved application to its verified Firebase identity', async (t) => {
  const record = worker({ firebaseUid: undefined });
  t.mock.method(Worker, 'findOne', async (query) => query.phoneNumber ? record : null);
  t.mock.method(Worker, 'findOneAndUpdate', async (filter, update) => {
    assert.deepEqual(filter.firebaseUid, { $exists: false });
    Object.assign(record, update.$set);
    return record;
  });
  const result = await request('session');
  assert.equal(result.status, 200);
  assert.equal(result.body.worker.applicationNumber, record.applicationNumber);
  assert.equal(record.firebaseUid, identity.uid);
});

test('reconciles an OTP-verified phone change by Firebase UID', async (t) => {
  const record = worker();
  t.mock.method(Worker, 'findOne', async () => record);
  t.mock.method(Worker, 'findOneAndUpdate', async (filter, update) => {
    assert.equal(filter.firebaseUid, 'uid-1');
    Object.assign(record, update.$set);
    return record;
  });
  identity = { uid: 'uid-1', phoneNumber: '+919876543211' };
  t.after(() => { identity = { uid: 'uid-1', phoneNumber: '+919876543210' }; });
  const result = await request('session');
  assert.equal(result.status, 200);
  assert.equal(record.phoneNumber, identity.phoneNumber);
});

test('does not relink a bound worker solely because a phone number matches', async (t) => {
  const record = worker({ firebaseUid: 'different-uid' });
  t.mock.method(Worker, 'findOne', async (query) => query.phoneNumber ? record : null);
  const result = await request('session');
  assert.equal(result.status, 409);
  assert.equal(result.body.error, 'worker_identity_conflict');
  assert.equal(record.firebaseUid, 'different-uid');
});

test('rejects a concurrent identity binding instead of overwriting it', async (t) => {
  const record = worker({ firebaseUid: undefined });
  t.mock.method(Worker, 'findOne', async (query) => query.phoneNumber ? record : null);
  t.mock.method(Worker, 'findOneAndUpdate', async () => null);
  const result = await request('session');
  assert.equal(result.status, 409);
  assert.equal(result.body.error, 'worker_identity_conflict');
});

test('updates availability only on approved worker records', async (t) => {
  const record = worker();
  let saved;
  t.mock.method(Worker, 'findOne', async () => record);
  t.mock.method(Worker, 'findOneAndUpdate', async (filter, update) => {
    saved = { filter, update };
    return record;
  });
  const result = await request('availability', 'PUT', { date: '2099-12-31', available: true });
  assert.equal(result.status, 200);
  assert.deepEqual(saved.filter, { _id: 'worker-1', status: 'APPROVED' });
  assert.deepEqual(saved.update, { $addToSet: { availableDates: '2099-12-31' } });
  const removed = await request('availability', 'PUT', { date: '2099-12-31', available: false });
  assert.equal(removed.status, 200);
  assert.deepEqual(saved.update, { $pull: { availableDates: '2099-12-31' } });
});

test('saves worker profile edits without replacing the worker identity', async (t) => {
  const record = worker();
  let saved;
  t.mock.method(Worker, 'findOne', async () => record);
  t.mock.method(Worker, 'findOneAndUpdate', async (filter, update) => {
    saved = { filter, updates: update.$set };
    return { ...record, ...update.$set };
  });
  const result = await request('profile', 'PUT', {
    name: 'Ravi Kumar',
    email: '',
    state: 'Karnataka',
    district: 'Udupi',
    city: 'Udupi',
    address: 'Main Road',
    pinCode: '576101',
  });
  assert.equal(result.status, 200);
  assert.equal(result.body.worker.name, 'Ravi Kumar');
  assert.equal(result.body.worker.applicationNumber, record.applicationNumber);
  assert.deepEqual(saved.filter, { _id: 'worker-1', status: 'APPROVED' });
  assert.equal(saved.updates.phoneNumber, undefined);
  assert.equal(saved.updates.firebaseUid, undefined);
});

test('held workers can sign in but cannot change anything', async (t) => {
  const record = worker({ accountStatus: 'held' });
  t.mock.method(Worker, 'findOne', async () => record);
  const update = t.mock.method(Worker, 'findOneAndUpdate', async () => record);
  const session = await request('session');
  assert.equal(session.status, 200);
  assert.equal(session.body.worker.accountStatus, 'held');
  for (const [path, method] of [
    ['availability', 'PUT'],
    ['profile', 'PUT'],
    ['language', 'PUT'],
    ['work-requests', 'POST'],
  ]) {
    const result = await request(path, method, {});
    assert.equal(result.body.error, 'account_on_hold', path);
  }
  assert.equal(update.mock.callCount(), 0);
});

test('suspended workers cannot sign in', async (t) => {
  t.mock.method(Worker, 'findOne', async () =>
    worker({ accountStatus: 'suspended' }),
  );
  const result = await request('session');
  assert.equal(result.status, 403);
  assert.equal(result.body.error, 'worker_suspended');
});

test('only unverified works can be requested', async (t) => {
  t.mock.method(Worker, 'findOne', async () => worker());
  const result = await request('work-requests', 'POST', {
    state: 'Karnataka',
    district: 'Udupi',
    pinCode: '576101',
    workTypes: ['Harvesting'],
    verificationDate: verificationDates()[0],
  });
  assert.equal(result.status, 400);
  assert.match(result.body.message, /not verified yet/);
});

test('unapproved workers cannot change availability', async (t) => {
  t.mock.method(Worker, 'findOne', async () => worker({ status: 'PENDING' }));
  const result = await request('availability', 'PUT', { date: '2099-12-31', available: true });
  assert.equal(result.status, 403);
});
