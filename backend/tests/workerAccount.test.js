const assert = require('node:assert/strict');
const test = require('node:test');

const app = require('../app');
const { validateWorkerProfile, validateAvailability } = require('../services/workerAccountService');

const profile = {
  name: 'Ravi',
  email: 'ravi@example.com',
  state: 'Karnataka',
  district: 'Udupi',
  city: 'Udupi',
  address: 'Main Road',
  pinCode: '576101',
};

test('validates editable profile fields and never changes work types', () => {
  const updates = validateWorkerProfile({ ...profile, workTypes: ['Weeding'] });
  assert.equal(updates.city, 'Udupi');
  assert.equal(updates.workTypes, undefined);
  for (const change of [
    { pinCode: '12' },
    { email: 'invalid' },
    { profileImage: 'not-an-image' },
  ]) {
    assert.throws(() => validateWorkerProfile({ ...profile, ...change }));
  }
});

test('availability accepts today and future dates in India only', () => {
  const now = new Date('2026-12-31T20:00:00Z');
  assert.deepEqual(validateAvailability({ date: '2027-01-01', available: true }, now), {
    date: '2027-01-01', available: true,
  });
  assert.deepEqual(validateAvailability({ date: '2037-01-01', available: false }, now), {
    date: '2037-01-01', available: false,
  });
  for (const body of [
    { date: '2026-12-31', available: true },
    { date: '2027-02-30', available: true },
    { date: '2027-01-01', available: 'true' },
  ]) {
    assert.throws(() => validateAvailability(body, now), { code: 'invalid_availability' });
  }
});

test('worker account updates require a Firebase token', async (t) => {
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  t.after(() => server.close());
  for (const path of ['profile', 'availability', 'language']) {
    const response = await fetch(`http://127.0.0.1:${server.address().port}/api/worker/${path}`, {
      method: 'PUT',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({}),
    });
    assert.equal(response.status, 401);
  }
});
