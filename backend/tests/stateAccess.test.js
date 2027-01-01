const assert = require('node:assert/strict');
const test = require('node:test');

const auth = require('../middleware/firebaseCustomerAuth');
const Customer = require('../models/Customer');
const StateSettings = require('../models/StateSettings');
const Worker = require('../models/WorkerApplication');

auth.requireFirebaseCustomer = (req, res, next) => {
  req.firebaseCustomer = { uid: 'uid-1', phoneNumber: '+919876543210' };
  next();
};
const app = require('../app');

// The stored setting; null until an admin changes it.
let settings = null;
StateSettings.findById = () => ({ lean: async () => settings });
StateSettings.updateOne = async (filter, update) => {
  settings = { enabled: update.$set.enabled };
};

async function withServer(t) {
  process.env.ADMIN_EMAIL = 'admin@example.com';
  process.env.ADMIN_PASSWORD = 'test-password';
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  t.after(() => server.close());
  return async (path, { body, token, method } = {}) => {
    const response = await fetch(
      `http://127.0.0.1:${server.address().port}/api${path}`,
      {
        method: method || (body ? 'POST' : 'GET'),
        headers: {
          'content-type': 'application/json',
          ...(token && { authorization: `Bearer ${token}` }),
        },
        body: body && JSON.stringify(body),
      },
    );
    return { status: response.status, body: await response.json() };
  };
}

test('only Kerala is open until an admin enables another state', async (t) => {
  settings = null;
  const call = await withServer(t);
  assert.deepEqual((await call('/states')).body.states, ['Kerala']);
  const slots = '/worker/slots?state=Karnataka&district=Udupi&works=1';
  assert.equal((await call(slots)).body.error, 'state_unavailable');

  const { token } = (
    await call('/admin/login', {
      body: { email: 'admin@example.com', password: 'test-password' },
    })
  ).body;
  const toggle = (name, enabled) =>
    call('/admin/states', { token, body: { name, enabled } });
  assert.equal((await toggle('Atlantis', true)).status, 400);
  await toggle('Karnataka', true);
  assert.deepEqual((await call('/states')).body.states, ['Kerala', 'Karnataka']);

  // Disabling every state must not bring the default back.
  await toggle('Kerala', false);
  await toggle('Karnataka', false);
  assert.deepEqual((await call('/states')).body.states, []);
});

test('accounts in a disabled state are blocked', async (t) => {
  settings = null;
  const customer = { accountStatus: 'active', state: 'Karnataka' };
  t.mock.method(Customer, 'findOne', async () => ({
    ...customer,
    phoneNumber: '+919876543210',
  }));
  t.mock.method(Worker, 'findOne', async () => ({
    status: 'APPROVED',
    accountStatus: 'active',
    state: 'Karnataka',
  }));
  const call = await withServer(t);
  for (const [path, options] of [
    ['/customer/session', { method: 'POST' }],
    ['/customer/me', {}],
    ['/worker/session', { method: 'POST' }],
  ]) {
    const result = await call(path, options);
    assert.equal(result.status, 403, path);
    assert.equal(result.body.error, 'state_unavailable', path);
  }
});
