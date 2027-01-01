const assert = require('node:assert/strict');
const test = require('node:test');

const {
  SLOTS_PER_DAY,
  reserveSlot,
  sessionsFor,
  slotDates,
} = require('../services/slotService');

const venue = (id, pinCode) => ({
  _id: id,
  name: `Venue ${id}`,
  address: 'Main Road',
  pinCode,
  documents: 'Aadhaar',
});
const venues = [
  venue('far', '560001'),
  venue('near', '576101'),
  venue('middle', '575001'),
];
const VenueModel = { find: () => ({ lean: async () => venues }) };

/** Behaves like the counter collection with its unique venue/date index. */
function dayModel(used = {}) {
  return {
    used,
    find: () => ({
      lean: async () =>
        Object.entries(used).map(([key, value]) => {
          const [venueId, date] = key.split(' ');
          return { venueId, date, used: value };
        }),
    }),
    findOneAndUpdate: async (filter, update) => {
      const key = `${filter.venueId} ${filter.date}`;
      if ((used[key] || 0) > filter.used.$lte) {
        throw Object.assign(new Error('duplicate'), { code: 11000 });
      }
      used[key] = (used[key] || 0) + update.$inc.used;
      return { used: used[key] };
    },
    updateOne: async (filter, update) => {
      const key = `${filter.venueId} ${filter.date}`;
      if (used[key] === filter.used) used[key] += update.$inc.used;
    },
  };
}

const request = (workTypes) => ({
  state: 'Karnataka',
  district: 'Udupi',
  pinCode: '576102',
  workTypes,
  verificationDate: '2027-01-02',
});
const works = ['Weeding', 'Harvesting', 'Irrigation'];
const times = (sessions) => sessions.map((s) => `${s.start} - ${s.end}`);

test('gives each work 20 minutes from 9 AM, skipping lunch', () => {
  assert.equal(SLOTS_PER_DAY, 24);
  assert.deepEqual(times(sessionsFor(works, 0)), [
    '9:00 AM - 9:20 AM',
    '9:20 AM - 9:40 AM',
    '9:40 AM - 10:00 AM',
  ]);
  assert.deepEqual(times(sessionsFor(works, 11)), [
    '12:40 PM - 1:00 PM',
    '2:00 PM - 2:20 PM',
    '2:20 PM - 2:40 PM',
  ]);
  assert.equal(sessionsFor(works, 21).at(-1).end, '6:00 PM');
});

test('continues after the last booking and moves on when a venue is full', async () => {
  const DayModel = dayModel();
  const models = { VenueModel, DayModel };
  const first = await reserveSlot(request(works), models);
  const second = await reserveSlot(request(['Weeding']), models);
  assert.equal(first.booking.venueId, 'near');
  assert.equal(second.booking.time, '10:00 AM - 10:20 AM');

  // Only 2 slots remain at the nearest venue, and 3 works would pass 6 PM.
  DayModel.used['near 2027-01-02'] = 22;
  const third = await reserveSlot(request(works), models);
  assert.equal(third.booking.venueId, 'middle');
  assert.equal(DayModel.used['near 2027-01-02'], 22);
});

test('marks a date unavailable when no venue has room for all works', async () => {
  const full = {
    'near 2027-01-02': 22,
    'middle 2027-01-02': 22,
    'far 2027-01-02': 22,
  };
  const now = new Date('2026-12-31T06:00:00Z');
  const open = async (workCount) => {
    const result = await slotDates(
      { state: 'Karnataka', district: 'Udupi', workCount },
      { now, VenueModel, DayModel: dayModel(full) },
    );
    return result.dates.find((d) => d.date === '2027-01-02').available;
  };
  assert.equal(await open(2), true);
  assert.equal(await open(3), false);
  await assert.rejects(
    reserveSlot(request(works), { VenueModel, DayModel: dayModel(full) }),
    { code: 'date_full' },
  );
});

test('released time is reused only if nobody booked after it', async () => {
  const DayModel = dayModel();
  const models = { VenueModel, DayModel };
  const first = await reserveSlot(request(works), models);
  await reserveSlot(request(['Weeding']), models);
  await first.release();
  assert.equal(DayModel.used['near 2027-01-02'], 4);
});

test('is closed in a district without venues', async () => {
  await assert.rejects(
    reserveSlot(request(works), {
      VenueModel: { find: () => ({ lean: async () => [] }) },
    }),
    { code: 'booking_closed' },
  );
});
