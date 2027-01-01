const Venue = require('../models/Venue');
const VenueDay = require('../models/VenueDay');
const { ApiError } = require('../errors');

const SLOT_MINUTES = 20;
// 9 AM to 1 PM and 2 PM to 6 PM.
const SESSION_STARTS = [9 * 60, 14 * 60];
const SLOTS_PER_SESSION = (4 * 60) / SLOT_MINUTES;
const SLOTS_PER_DAY = SESSION_STARTS.length * SLOTS_PER_SESSION;

const BOOKING_WINDOW_DAYS = 30;
const IST_OFFSET_MS = 5.5 * 60 * 60 * 1000;
const DAY_MS = 24 * 60 * 60 * 1000;

/** Bookable days: the next 30 days in India, Monday to Saturday. */
function verificationDates(now = new Date()) {
  const dates = [];
  for (let offset = 1; offset <= BOOKING_WINDOW_DAYS; offset += 1) {
    const day = new Date(now.getTime() + IST_OFFSET_MS + offset * DAY_MS);
    if (day.getUTCDay() !== 0) dates.push(day.toISOString().slice(0, 10));
  }
  return dates;
}

function clock(minutes) {
  const hour = Math.floor(minutes / 60);
  const minute = String(minutes % 60).padStart(2, '0');
  return `${hour % 12 || 12}:${minute} ${hour < 12 ? 'AM' : 'PM'}`;
}

/** One 20-minute session per work, continuing after lunch when needed. */
function sessionsFor(workTypes, firstSlot) {
  return workTypes.map((workType, index) => {
    const slot = firstSlot + index;
    const start =
      SESSION_STARTS[Math.floor(slot / SLOTS_PER_SESSION)] +
      (slot % SLOTS_PER_SESSION) * SLOT_MINUTES;
    return { workType, start: clock(start), end: clock(start + SLOT_MINUTES) };
  });
}

function sharedPrefix(a, b) {
  let length = 0;
  while (length < a.length && a[length] === b[length]) length += 1;
  return length;
}

// PIN codes are hierarchical: more shared leading digits means closer.
function nearestFirst(venues, pinCode) {
  return [...venues].sort(
    (a, b) =>
      sharedPrefix(b.pinCode, pinCode) - sharedPrefix(a.pinCode, pinCode) ||
      Math.abs(a.pinCode - pinCode) - Math.abs(b.pinCode - pinCode),
  );
}

const venueText = (venue) =>
  `${venue.name}, ${venue.address} - ${venue.pinCode}`;

/** Which dates still have room for `workCount` works in the district. */
async function slotDates(
  { state, district, workCount },
  { now, VenueModel = Venue, DayModel = VenueDay } = {},
) {
  const venues = await VenueModel.find({ state, district }).lean();
  const dates = verificationDates(now);
  const days = await DayModel.find({
    venueId: { $in: venues.map((venue) => venue._id) },
    date: { $in: dates },
  }).lean();
  const used = new Map(
    days.map((day) => [`${day.venueId} ${day.date}`, day.used]),
  );
  return {
    venueCount: venues.length,
    dates: dates.map((date) => ({
      date,
      available: venues.some(
        (venue) =>
          (used.get(`${venue._id} ${date}`) || 0) + workCount <= SLOTS_PER_DAY,
      ),
    })),
  };
}

/** Takes the next `count` slots of a venue's day, or returns null if full. */
async function claim(venueId, date, count, DayModel) {
  // The retry covers two workers creating the day's first record at once.
  for (let attempt = 0; attempt < 2; attempt += 1) {
    try {
      const day = await DayModel.findOneAndUpdate(
        { venueId, date, used: { $lte: SLOTS_PER_DAY - count } },
        { $inc: { used: count } },
        { upsert: true, returnDocument: 'after' },
      );
      return day.used - count;
    } catch (error) {
      if (error.code !== 11000) throw error;
    }
  }
  return null;
}

/**
 * Reserves time at the venue nearest to the worker's PIN code, moving to the
 * next venue when it is full. Call `release` if the booking cannot be saved.
 */
async function reserveSlot(
  { state, district, pinCode, workTypes, verificationDate },
  { VenueModel = Venue, DayModel = VenueDay } = {},
) {
  const venues = await VenueModel.find({ state, district }).lean();
  if (!venues.length) {
    throw new ApiError(
      409,
      'booking_closed',
      'Verification booking is not open in this district yet.',
    );
  }

  const count = workTypes.length;
  for (const venue of nearestFirst(venues, pinCode)) {
    const firstSlot = await claim(venue._id, verificationDate, count, DayModel);
    if (firstSlot === null) continue;
    const sessions = sessionsFor(workTypes, firstSlot);
    return {
      booking: {
        verificationDate,
        venueId: venue._id,
        venue: venueText(venue),
        documents: venue.documents,
        time: `${sessions[0].start} - ${sessions.at(-1).end}`,
        sessions,
      },
      // Only undone while nobody has booked after it.
      release: () =>
        DayModel.updateOne(
          { venueId: venue._id, date: verificationDate, used: firstSlot + count },
          { $inc: { used: -count } },
        ),
    };
  }

  throw new ApiError(
    409,
    'date_full',
    'No verification time is left on this date. Choose another date.',
  );
}

/** Creates the indexes and removes the one used by the old slot numbers. */
async function prepareSlotData(ApplicationModel) {
  await Venue.init();
  await VenueDay.init();
  await ApplicationModel.init();
  try {
    await ApplicationModel.collection.dropIndex(
      'verificationDate_1_slotNumber_1',
    );
  } catch (error) {
    if (error.codeName !== 'IndexNotFound') throw error;
  }
}

module.exports = {
  SLOTS_PER_DAY,
  nearestFirst,
  prepareSlotData,
  reserveSlot,
  sessionsFor,
  slotDates,
  venueText,
  verificationDates,
};
