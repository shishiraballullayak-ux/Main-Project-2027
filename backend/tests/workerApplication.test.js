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
  workTypes: ['Harvesting'],
  verificationDate: '2027-01-01',
};

function fakeModel({ previous = null, taken = [], collisions = 0 } = {}) {
  const slots = [...taken];
  let remainingCollisions = collisions;
  return {
    findOne: async () => previous,
    distinct: async () => slots,
    create: async (record) => {
      if (remainingCollisions > 0) {
        remainingCollisions -= 1;
        slots.push(record.slotNumber);
        throw Object.assign(new Error('duplicate'), {
          code: 11000,
          keyPattern: { verificationDate: 1, slotNumber: 1 },
        });
      }
      return record;
    },
  };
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

test('takes the next free slot, retrying when another worker wins it', async () => {
  const application = await createApplication(input, {
    ApplicationModel: fakeModel({ taken: [1, 2], collisions: 1 }),
  });
  assert.equal(application.slotNumber, 4);
  assert.equal(application.status, 'INITIATED');
  assert.match(application.applicationNumber, /^AGR-WRK-[A-Z0-9]{6}$/);
});

test('closes a date after 20 workers', async () => {
  const taken = Array.from({ length: 20 }, (_, index) => index + 1);
  await assert.rejects(
    createApplication(input, { ApplicationModel: fakeModel({ taken }) }),
    { code: 'date_full' },
  );
});

test('allows only one active application per mobile number', async () => {
  await assert.rejects(
    createApplication(input, {
      ApplicationModel: fakeModel({ previous: { status: 'PENDING' } }),
    }),
    { code: 'already_applied' },
  );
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
