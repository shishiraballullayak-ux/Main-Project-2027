const assert = require('node:assert/strict');
const test = require('node:test');

const app = require('../app');

async function withServer(run) {
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  try {
    const address = server.address();
    await run(`http://127.0.0.1:${address.port}`);
  } finally {
    await new Promise((resolve, reject) => {
      server.close((error) => (error ? reject(error) : resolve()));
    });
  }
}

test('health endpoint remains public', async () => {
  await withServer(async (baseUrl) => {
    const response = await fetch(`${baseUrl}/health`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { status: 'ok' });
  });
});

test('customer session creation requires a Firebase ID token', async () => {
  await withServer(async (baseUrl) => {
    const response = await fetch(`${baseUrl}/api/customer/session`, {
      method: 'POST',
    });
    assert.equal(response.status, 401);
    assert.equal((await response.json()).error, 'authentication_required');
  });
});

test('customer profile endpoints require a Firebase ID token', async () => {
  await withServer(async (baseUrl) => {
    const [profile, update] = await Promise.all([
      fetch(`${baseUrl}/api/customer/me`),
      fetch(`${baseUrl}/api/customer/profile`, {
        method: 'PUT',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({}),
      }),
    ]);

    assert.equal(profile.status, 401);
    assert.equal(update.status, 401);
  });
});
