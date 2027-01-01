const express = require('express');
const { rateLimit } = require('express-rate-limit');

const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { requireFirebaseCustomer } = require('../middleware/firebaseCustomerAuth');
const { normalizeVerifiedPhoneNumber } = require('../services/customerAccountService');
const { validateWorkerProfile, validateAvailability } = require('../services/workerAccountService');
const Customer = require('../models/Customer');
const { reserveSlot, slotDates } = require('../services/slotService');
const { assertStateEnabled } = require('../services/stateService');
const {
  createApplication,
  validateApplicationInput,
  validateBookingInput,
} = require('../services/workerApplicationService');

const router = express.Router();

const applyLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  // Mobile carriers share one address among many users.
  limit: 30,
  // Mistakes in the form should not use up the allowance.
  skipFailedRequests: true,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  message: {
    error: 'too_many_requests',
    message: 'Too many applications from this network. Try again later.',
  },
});

function serializeBooking(booking) {
  return {
    verificationDate: booking.verificationDate,
    venue: booking.venue || '',
    sessions: (booking.sessions || []).map(({ workType, start, end }) => ({
      workType,
      start,
      end,
    })),
    workTypes: [...booking.workTypes],
    status: booking.status,
  };
}

function serializeWorker(application) {
  return {
    ...serializeBooking(application),
    applicationNumber: application.applicationNumber,
    name: application.name,
    phoneNumber: application.phoneNumber,
    email: application.email,
    age: application.age,
    state: application.state,
    district: application.district,
    city: application.city || '',
    address: application.address || '',
    pinCode: application.pinCode || '',
    profileImage: application.profileImage || '',
    language: application.language || 'en',
    availableDates: application.availableDates || [],
    accountStatus: application.accountStatus || 'active',
    workRequest: application.workRequest
      ? serializeBooking(application.workRequest)
      : null,
  };
}

router.get('/options', (req, res) => {
  res.json({ workTypes: WorkerApplication.WORK_TYPES });
});

router.get('/slots', async (req, res) => {
  const { state, district } = req.query;
  const workCount = Number(req.query.works);
  if (
    typeof state !== 'string' ||
    typeof district !== 'string' ||
    !Number.isInteger(workCount) ||
    workCount < 1 ||
    workCount > WorkerApplication.WORK_TYPES.length
  ) {
    throw new ApiError(400, 'invalid_request', 'Choose a district and works.');
  }
  await assertStateEnabled(state);
  res.json(await slotDates({ state, district, workCount }));
});

router.post('/applications', applyLimiter, async (req, res) => {
  const data = validateApplicationInput(req.body);
  await assertStateEnabled(data.state);
  const application = await createApplication(data);
  res.status(201).json({ application: serializeWorker(application) });
});

// Worker login: the phone number is verified by Firebase OTP.
async function requireWorker(req, res, next) {
  const phoneNumber = normalizeVerifiedPhoneNumber(
    req.firebaseCustomer.phoneNumber,
  );
  let application = await WorkerApplication.findOne({ firebaseUid: req.firebaseCustomer.uid });
  if (!application) application = await WorkerApplication.findOne({ phoneNumber });
  if (!application) {
    throw new ApiError(
      404,
      'worker_not_found',
      'No worker application was found for this number. Please apply first.',
    );
  }
  if (application.accountStatus === 'suspended') {
    throw new ApiError(
      403,
      'worker_suspended',
      'Your account is suspended. Contact AgriHire support.',
    );
  }
  await assertStateEnabled(application.state);
  if (application.status !== 'APPROVED') {
    throw new ApiError(
      403,
      'worker_not_approved',
      `Your application ${application.applicationNumber} is ${application.status}. ` +
        'You can log in once it is approved.',
    );
  }
  if (application.firebaseUid && application.firebaseUid !== req.firebaseCustomer.uid) {
    throw new ApiError(
      409,
      'worker_identity_conflict',
      'This worker account is linked to another sign-in. Contact support.',
    );
  }
  if (application.firebaseUid !== req.firebaseCustomer.uid || application.phoneNumber !== phoneNumber) {
    try {
      const filter = {
        _id: application._id,
        status: 'APPROVED',
        phoneNumber: application.phoneNumber,
        firebaseUid: application.firebaseUid || { $exists: false },
      };
      application = await WorkerApplication.findOneAndUpdate(
        filter,
        { $set: { firebaseUid: req.firebaseCustomer.uid, phoneNumber } },
        { returnDocument: 'after', runValidators: true },
      );
      if (!application) {
        throw new ApiError(409, 'worker_identity_conflict', 'Your worker account changed. Please retry.');
      }
    } catch (error) {
      if (error.code === 11000) {
        throw new ApiError(409, 'worker_identity_conflict', 'This mobile number or sign-in is linked to another worker. Contact support.');
      }
      throw error;
    }
  }
  req.worker = application;
  return next();
}

// A held account can be viewed but not changed.
function requireUnheld(req, res, next) {
  if (req.worker.accountStatus === 'held') {
    throw new ApiError(
      403,
      'account_on_hold',
      'Your account is on hold, so changes are not allowed. Contact AgriHire support.',
    );
  }
  return next();
}

const workerWrite = [requireFirebaseCustomer, requireWorker, requireUnheld];

router.post('/session', requireFirebaseCustomer, requireWorker, async (req, res) => {
  const application = req.worker;
  res.json({ worker: serializeWorker(application) });
});

router.put('/profile', workerWrite, async (req, res) => {
  const updates = validateWorkerProfile(req.body);
  await assertStateEnabled(updates.state);
  const worker = await WorkerApplication.findOneAndUpdate(
    { _id: req.worker._id, status: 'APPROVED' },
    { $set: updates },
    { returnDocument: 'after', runValidators: true },
  );
  if (!worker) throw new ApiError(403, 'worker_not_approved', 'This worker account is no longer approved.');
  res.json({ worker: serializeWorker(worker) });
});

router.put('/availability', workerWrite, async (req, res) => {
  const { date, available } = validateAvailability(req.body);
  const worker = await WorkerApplication.findOneAndUpdate(
    { _id: req.worker._id, status: 'APPROVED' },
    available ? { $addToSet: { availableDates: date } } : { $pull: { availableDates: date } },
    { returnDocument: 'after', runValidators: true },
  );
  if (!worker) throw new ApiError(403, 'worker_not_approved', 'This worker account is no longer approved.');
  res.json({ worker: serializeWorker(worker) });
});

router.put('/language', workerWrite, async (req, res) => {
  if (!Customer.LANGUAGES.includes(req.body?.language)) {
    throw new ApiError(400, 'invalid_language', 'This language is not supported.');
  }
  const worker = await WorkerApplication.findOneAndUpdate(
    { _id: req.worker._id, status: 'APPROVED' },
    { $set: { language: req.body.language } },
    { returnDocument: 'after', runValidators: true },
  );
  if (!worker) throw new ApiError(403, 'worker_not_approved', 'This worker account is no longer approved.');
  res.json({ worker: serializeWorker(worker) });
});

// An approved worker books verification for more works.
router.post('/work-requests', workerWrite, async (req, res) => {
  const booking = validateBookingInput(req.body);
  await assertStateEnabled(booking.state);
  if (booking.workTypes.some((work) => req.worker.workTypes.includes(work))) {
    throw new ApiError(400, 'invalid_application', 'Choose only works that are not verified yet.');
  }
  const pending = () =>
    new ApiError(409, 'request_pending', 'You already have a request waiting for verification.');
  if (req.worker.workRequest) throw pending();

  const reservation = await reserveSlot(booking);
  let worker;
  try {
    worker = await WorkerApplication.findOneAndUpdate(
      { _id: req.worker._id, status: 'APPROVED', workRequest: { $exists: false } },
      {
        $set: {
          workRequest: {
            ...reservation.booking,
            workTypes: booking.workTypes,
            status: 'INITIATED',
          },
        },
      },
      { returnDocument: 'after', runValidators: true },
    );
    if (!worker) throw pending();
  } catch (error) {
    await reservation.release();
    throw error;
  }
  res.status(201).json({ worker: serializeWorker(worker) });
});

module.exports = router;
