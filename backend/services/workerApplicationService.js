const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { generateAccountNumber } = require('./customerAccountService');
const { reserveSlot, verificationDates } = require('./slotService');

const { WORK_TYPES } = WorkerApplication;
const APPLICATION_NUMBER_ATTEMPTS = 3;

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

/** What is needed to book verification time. */
function validateBookingInput(body, { now } = {}) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw invalid('Application details are required.');
  }

  const pinCode = typeof body.pinCode === 'string' ? body.pinCode.trim() : '';
  if (!/^\d{6}$/.test(pinCode)) {
    throw invalid('Enter a valid six-digit PIN code.');
  }

  const workTypes = Array.isArray(body.workTypes) ? [...new Set(body.workTypes)] : [];
  if (!workTypes.length || !workTypes.every((type) => WORK_TYPES.includes(type))) {
    throw invalid('Select at least one type of work.');
  }

  if (!verificationDates(now).includes(body.verificationDate)) {
    throw invalid('Choose an available verification date.');
  }

  return {
    state: requiredText(body, 'state', 'State', 100),
    district: requiredText(body, 'district', 'District', 100),
    pinCode,
    workTypes,
    verificationDate: body.verificationDate,
  };
}

function validateApplicationInput(body, { now } = {}) {
  const booking = validateBookingInput(body, { now });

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

  return {
    name: requiredText(body, 'name', 'Name', 100),
    phoneNumber: `+91${phone}`,
    email,
    age: body.age,
    ...booking,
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
 * Books verification time and saves an application. A rejected applicant may
 * apply again, which replaces the earlier application.
 */
async function createApplication(
  data,
  { ApplicationModel = WorkerApplication, reserve = reserveSlot } = {},
) {
  const previous = await ApplicationModel.findOne({
    phoneNumber: data.phoneNumber,
  });
  if (
    previous &&
    (previous.status !== 'REJECTED' ||
      ['held', 'suspended'].includes(previous.accountStatus))
  ) {
    throw alreadyApplied();
  }

  const { booking, release } = await reserve(data);
  try {
    // A collision here means the random application number was already used.
    for (let attempt = 1; ; attempt += 1) {
      const record = {
        ...data,
        ...booking,
        applicationNumber: generateAccountNumber().replace('CUS', 'WRK'),
        status: 'INITIATED',
        rejectionReason: '',
        failedWorks: [],
      };
      try {
        if (!previous) return await ApplicationModel.create(record);
        const replaced = await ApplicationModel.findOneAndUpdate(
          {
            _id: previous._id,
            status: 'REJECTED',
            accountStatus: { $nin: ['held', 'suspended'] },
          },
          { $set: record, $unset: { lastMessage: 1, slotNumber: 1 } },
          { returnDocument: 'after', runValidators: true },
        );
        if (!replaced) throw alreadyApplied();
        return replaced;
      } catch (error) {
        if (error.code !== 11000) throw error;
        if (error.keyPattern?.phoneNumber) throw alreadyApplied();
        if (attempt >= APPLICATION_NUMBER_ATTEMPTS) throw error;
      }
    }
  } catch (error) {
    await release();
    throw error;
  }
}

module.exports = {
  createApplication,
  validateApplicationInput,
  validateBookingInput,
  verificationDates,
};
