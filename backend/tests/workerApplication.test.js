const assert = require('node:assert/strict');
const test = require('node:test');

const app = require('../app');
const { sendSms } = require('../services/smsService');
const {
  createApplication,
  validateApplicationInput,
  verificationDates,
} = require('../services/workerApplicationService');

// Thursday, 31 December 2026 in India.
const now = new Date('2026-12-31T06:00:00Z');

const input = {
  name: 'Ravi',
  phoneNumber: '9876543210',
  age: 30,
  state: 'Karnataka',
  district: 'Udupi',
  pinCode: '576101',
  workTypes: ['Harvesting'],
  verificationDate: '2027-01-01',
};

function fakeModel({ previous = null, failure } = {}) {
  return {
    findOne: async () => previous,
    create: async (record) => {
      if (failure) throw failure;
      return record;
    },
  };
}

function fakeReserve() {
  const calls = { reserved: 0, released: 0 };
  const reserve = async () => {
    calls.reserved += 1;
    return {
      booking: { time: '9:00 AM - 9:20 AM' },
      release: async () => {
        calls.released += 1;
      },
    };
  };
  return { calls, reserve };
}

test('offers the next 30 days in India without Sundays', () => {
  const dates = verificationDates(now);
  assert.equal(dates[0], '2027-01-01');
  assert.equal(dates.at(-1), '2027-01-30');
  assert.ok(!dates.includes('2027-01-03'));
  assert.equal(dates.length, 26);
  // 20:00 UTC is already the next day in India.
  assert.equal(
    verificationDates(new Date('2026-12-31T20:00:00Z'))[0],
    '2027-01-02',
  );
});

test('rejects under-age workers, unknown work and closed dates', () => {
  assert.equal(
    validateApplicationInput(input, { now }).phoneNumber,
    '+919876543210',
  );
  for (const change of [
    { age: 17 },
    { phoneNumber: '12345' },
    { workTypes: [] },
    { workTypes: ['Flying'] },
    { verificationDate: '2027-01-03' },
  ]) {
    assert.throws(
      () => validateApplicationInput({ ...input, ...change }, { now }),
      { code: 'invalid_application' },
    );
  }
});

test('books time before saving the application', async () => {
  const { calls, reserve } = fakeReserve();
  const application = await createApplication(input, {
    ApplicationModel: fakeModel(),
    reserve,
  });
  assert.equal(application.time, '9:00 AM - 9:20 AM');
  assert.equal(application.status, 'INITIATED');
  assert.match(application.applicationNumber, /^AGR-WRK-[A-Z0-9]{6}$/);
  assert.deepEqual(calls, { reserved: 1, released: 0 });
});

test('frees the booked time when the application cannot be saved', async () => {
  const { calls, reserve } = fakeReserve();
  const failure = Object.assign(new Error('duplicate'), {
    code: 11000,
    keyPattern: { phoneNumber: 1 },
  });
  await assert.rejects(
    createApplication(input, {
      ApplicationModel: fakeModel({ failure }),
      reserve,
    }),
    { code: 'already_applied' },
  );
  assert.deepEqual(calls, { reserved: 1, released: 1 });
});

test('allows only one active application per mobile number', async () => {
  for (const previous of [
    { status: 'PENDING' },
    { status: 'REJECTED', accountStatus: 'suspended' },
  ]) {
    const { calls, reserve } = fakeReserve();
    await assert.rejects(
      createApplication(input, {
        ApplicationModel: fakeModel({ previous }),
        reserve,
      }),
      { code: 'already_applied' },
    );
    assert.equal(calls.reserved, 0);
  }
});

test('sends through SMSGate only when it is configured', async () => {
  assert.equal(await sendSms('+919876543210', 'Hi', { env: {} }), 'manual');

  let sent;
  const env = { SMSGATE_USERNAME: 'user', SMSGATE_PASSWORD: 'secret' };
  const delivery = await sendSms('+919876543210', 'Hi', {
    env,
    fetchImpl: async (url, options) => {
      sent = JSON.parse(options.body);
      return { ok: true };
    },
  });
  assert.equal(delivery, 'queued');
  assert.deepEqual(sent, {
    textMessage: { text: 'Hi' },
    phoneNumbers: ['+919876543210'],
  });
});

test('admin routes need the admin sign-in', async (t) => {
  process.env.ADMIN_EMAIL = 'admin@example.com';
  process.env.ADMIN_PASSWORD = 'test-password';
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  t.after(() => server.close());
  const baseUrl = `http://127.0.0.1:${server.address().port}/api/admin`;
  const login = (password) =>
    fetch(`${baseUrl}/login`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ email: 'admin@example.com', password }),
    });

  assert.equal((await fetch(`${baseUrl}/applications`)).status, 401);
  assert.equal((await login('wrong')).status, 401);

  const { token } = await (await login('test-password')).json();
  const headers = { authorization: `Bearer ${token}` };
  const logout = await fetch(`${baseUrl}/logout`, { method: 'POST', headers });
  assert.equal(logout.status, 204);
  const afterLogout = await fetch(`${baseUrl}/applications`, { headers });
  assert.equal(afterLogout.status, 401);
});
