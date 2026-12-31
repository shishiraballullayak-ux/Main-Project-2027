const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { generateAccountNumber } = require('./customerAccountService');

const { WORK_TYPES, SLOTS_PER_DAY } = WorkerApplication;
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

async function availableDates({
  now,
  ApplicationModel = WorkerApplication,
} = {}) {
  const dates = verificationDates(now);
  const booked = await ApplicationModel.aggregate([
    { $match: { verificationDate: { $in: dates } } },
    { $group: { _id: '$verificationDate', count: { $sum: 1 } } },
  ]);
  const counts = new Map(booked.map(({ _id, count }) => [_id, count]));
  return dates.map((date) => ({
    date,
    remaining: Math.max(0, SLOTS_PER_DAY - (counts.get(date) || 0)),
  }));
}

function invalid(message) {
  return new ApiError(400, 'invalid_application', message);
}

function requiredText(body, field, label, maxLength) {
  const value = typeof body[field] === 'string' ? body[field].trim() : '';
  if (!value || value.length > maxLength) {
    throw invalid(`${label} is required (up to ${maxLength} characters).`);
  }
  return value;
}

function validateApplicationInput(body, { now } = {}) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw invalid('Application details are required.');
  }

  const phone = typeof body.phoneNumber === 'string' ? body.phoneNumber.trim() : '';
  if (!/^[6-9]\d{9}$/.test(phone)) {
    throw invalid('Enter a valid 10-digit Indian mobile number.');
  }

  const email = typeof body.email === 'string' ? body.email.trim() : '';
  if (email.length > 254 || (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))) {
    throw invalid('Enter a valid email address or leave it empty.');
  }

  if (!Number.isInteger(body.age) || body.age < 18 || body.age > 65) {
    throw invalid('Age must be between 18 and 65.');
  }

  const workTypes = Array.isArray(body.workTypes) ? [...new Set(body.workTypes)] : [];
  if (!workTypes.length || !workTypes.every((type) => WORK_TYPES.includes(type))) {
    throw invalid('Select at least one type of work.');
  }

  if (!verificationDates(now).includes(body.verificationDate)) {
    throw invalid('Choose an available verification date.');
  }

  return {
    name: requiredText(body, 'name', 'Name', 100),
    phoneNumber: `+91${phone}`,
    email,
    age: body.age,
    state: requiredText(body, 'state', 'State', 100),
    district: requiredText(body, 'district', 'District', 100),
    workTypes,
    verificationDate: body.verificationDate,
  };
}

function alreadyApplied() {
  return new ApiError(
    409,
    'already_applied',
    'An application already exists for this mobile number.',
  );
}

/**
 * Saves an application in a free slot of the chosen day. A rejected applicant
 * may apply again, which replaces the earlier application.
 */
async function createApplication(
  data,
  { ApplicationModel = WorkerApplication } = {},
) {
  const previous = await ApplicationModel.findOne({
    phoneNumber: data.phoneNumber,
  });
  if (previous && previous.status !== 'REJECTED') throw alreadyApplied();

  // Each collision means another worker took that slot first.
  for (let attempt = 0; attempt <= SLOTS_PER_DAY; attempt += 1) {
    const taken = new Set(
      await ApplicationModel.distinct('slotNumber', {
        verificationDate: data.verificationDate,
      }),
    );
    let slotNumber = 1;
    while (taken.has(slotNumber)) slotNumber += 1;
    if (slotNumber > SLOTS_PER_DAY) break;

    const record = {
      ...data,
      slotNumber,
      applicationNumber: generateAccountNumber().replace('CUS', 'WRK'),
      status: 'INITIATED',
      venue: '',
      time: '',
      documents: '',
      rejectionReason: '',
    };
    try {
      if (!previous) return await ApplicationModel.create(record);
      const replaced = await ApplicationModel.findOneAndUpdate(
        { _id: previous._id, status: 'REJECTED' },
        { $set: record, $unset: { lastMessage: 1 } },
        { returnDocument: 'after', runValidators: true },
      );
      if (!replaced) throw alreadyApplied();
      return replaced;
    } catch (error) {
      if (error.code !== 11000) throw error;
      if (error.keyPattern?.phoneNumber) throw alreadyApplied();
    }
  }

  throw new ApiError(
    409,
    'date_full',
    'All verification slots on this date are taken. Choose another date.',
  );
}

module.exports = {
  availableDates,
  createApplication,
  validateApplicationInput,
  verificationDates,
};
