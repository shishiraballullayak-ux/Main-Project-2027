const assert = require('node:assert/strict');
const test = require('node:test');

const auth = require('../middleware/firebaseCustomerAuth');
const Customer = require('../models/Customer');
const StateSettings = require('../models/StateSettings');
StateSettings.findById = () => ({ lean: async () => null });

// Stubbed before loading the app, which captures the middleware on require.
auth.requireFirebaseCustomer = (req, res, next) => {
  req.firebaseCustomer = { uid: 'uid-1', phoneNumber: '+919876543210' };
  next();
};
const app = require('../app');

const profile = {
  name: 'Customer',
  email: '',
  address: '3 Test Street',
  state: 'Kerala',
  district: 'Ernakulam',
  location: 'Kochi',
  pinCode: '682001',
};
const photo = `data:image/jpeg;base64,${Buffer.alloc(100 * 1024).toString('base64')}`;

async function putProfile(t, body, route = 'profile') {
  let saved;
  t.mock.method(Customer, 'findOne', async () => ({
    _id: 'id-1',
    accountStatus: 'active',
  }));
  t.mock.method(Customer, 'findByIdAndUpdate', async (id, update) => {
    saved = update.$set;
    return { _id: id, profileComplete: true, ...saved };
  });
  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  try {
    const response = await fetch(
      `http://127.0.0.1:${server.address().port}/api/customer/${route}`,
      {
        method: 'PUT',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify(body),
      },
    );
    return { status: response.status, saved };
  } finally {
    server.close();
  }
}

test('saves a profile photo and clears an emptied email', async (t) => {
  const { status, saved } = await putProfile(t, { ...profile, profileImage: photo });
  assert.equal(status, 200);
  assert.equal(saved.profileImage, photo);
  assert.equal(saved.email, '');
});

test('deletes the photo only when an empty one is sent', async (t) => {
  const removed = await putProfile(t, { ...profile, profileImage: '' });
  assert.equal(removed.saved.profileImage, '');

  const untouched = await putProfile(t, profile);
  assert.equal('profileImage' in untouched.saved, false);
});

test('saves only supported languages to the account', async (t) => {
  const saved = await putProfile(t, { language: 'ml' }, 'language');
  assert.equal(saved.status, 200);
  assert.deepEqual(saved.saved, { language: 'ml' });

  const rejected = await putProfile(t, { language: 'fr' }, 'language');
  assert.equal(rejected.status, 400);
  assert.equal(rejected.saved, undefined);
});

test('rejects photos that are not small images', async (t) => {
  const tooLarge = `data:image/png;base64,${Buffer.alloc(701 * 1024).toString('base64')}`;
  for (const profileImage of [tooLarge, 'data:text/html;base64,PGI+', 'https://x.test/a.png']) {
    const { status, saved } = await putProfile(t, { ...profile, profileImage });
    assert.equal(status, 400);
    assert.equal(saved, undefined);
  }
});
