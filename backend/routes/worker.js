const express = require('express');
const { rateLimit } = require('express-rate-limit');

const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { requireFirebaseCustomer } = require('../middleware/firebaseCustomerAuth');
const { normalizeVerifiedPhoneNumber } = require('../services/customerAccountService');
const {
  availableDates,
  createApplication,
  validateApplicationInput,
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

function serializeWorker(application) {
  return {
    applicationNumber: application.applicationNumber,
    name: application.name,
    phoneNumber: application.phoneNumber,
    email: application.email,
    age: application.age,
    state: application.state,
    district: application.district,
    workTypes: application.workTypes,
    verificationDate: application.verificationDate,
    slotNumber: application.slotNumber,
    status: application.status,
  };
}

router.get('/options', async (req, res) => {
  res.json({
    workTypes: WorkerApplication.WORK_TYPES,
    dates: await availableDates(),
  });
});

router.post('/applications', applyLimiter, async (req, res) => {
  const application = await createApplication(
    validateApplicationInput(req.body),
  );
  res.status(201).json({ application: serializeWorker(application) });
});

// Worker login: the phone number is verified by Firebase OTP.
router.post('/session', requireFirebaseCustomer, async (req, res) => {
  const phoneNumber = normalizeVerifiedPhoneNumber(
    req.firebaseCustomer.phoneNumber,
  );
  const application = await WorkerApplication.findOne({ phoneNumber });
  if (!application) {
    throw new ApiError(
      404,
      'worker_not_found',
      'No worker application was found for this number. Please apply first.',
    );
  }
  if (application.status !== 'APPROVED') {
    throw new ApiError(
      403,
      'worker_not_approved',
      `Your application ${application.applicationNumber} is ${application.status}. ` +
        'You can log in once it is approved.',
    );
  }
  res.json({ worker: serializeWorker(application) });
});

module.exports = router;
