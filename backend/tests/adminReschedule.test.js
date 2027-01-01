const assert = require('node:assert/strict');
const test = require('node:test');

const StateSettings = require('../models/StateSettings');
const Venue = require('../models/Venue');
const VenueDay = require('../models/VenueDay');
const Worker = require('../models/WorkerApplication');
const app = require('../app');
const { verificationDates } = require('../services/slotService');

const venue = {
  _id: 'venue-1',
  state: 'Kerala',
  district: 'Ernakulam',
  name: 'Kochi centre',
  address: 'MG Road',
  pinCode: '682001',
  documents: 'Aadhaar',
};
const id = '0123456789abcdef01234567';

test('books a new slot for a worker who missed verification', async (t) => {
  process.env.ADMIN_EMAIL = 'admin@example.com';
  process.env.ADMIN_PASSWORD = 'test-password';
  const record = {
    status: 'PENDING',
    venueId: 'venue-1',
    workTypes: ['Weeding'],
    phoneNumber: '+919876543210',
    async save() {},
  };
  let conflict = false;
  t.mock.method(StateSettings, 'findById', () => ({ lean: async () => null }));
  t.mock.method(Worker, 'findById', async () => record);
  t.mock.method(Worker, 'findOneAndUpdate', async (filter, update) =>
    conflict ? null : Object.assign(record, update.$set),
  );
  t.mock.method(Venue, 'findById', () => ({ lean: async () => venue }));
  t.mock.method(Venue, 'find', () => ({ lean: async () => [venue] }));
  const claim = t.mock.method(VenueDay, 'findOneAndUpdate', async () => ({
    used: 1,
  }));
  const release = t.mock.method(VenueDay, 'updateOne', async () => {});

  const server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  t.after(() => server.close());
  const url = `http://127.0.0.1:${server.address().port}/api/admin`;
  const post = (path, body, token) =>
    fetch(url + path, {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        authorization: `Bearer ${token}`,
      },
      body: JSON.stringify(body),
    });
  const { token } = await (
    await post('/login', {
      email: 'admin@example.com',
      password: 'test-password',
    })
  ).json();
  const reschedule = (date) =>
    post(`/applications/${id}/reschedule`, { date }, token);
  const date = verificationDates()[3];

  assert.equal((await reschedule('2000-01-01')).status, 400);
  assert.equal((await reschedule(date)).status, 200);
  assert.equal(record.verificationDate, date);
  assert.equal(record.time, '9:00 AM - 9:20 AM');
  assert.match(record.lastMessage.text, /Weeding: 9:00 AM - 9:20 AM/);

  // The new slot is freed if the application changed in the meantime.
  conflict = true;
  assert.equal((await reschedule(date)).status, 409);
  assert.equal(release.mock.callCount(), 1);

  record.status = 'APPROVED';
  assert.equal((await reschedule(date)).status, 409);
  assert.equal(claim.mock.callCount(), 2);
});
