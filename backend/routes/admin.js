const express = require('express');
const { rateLimit } = require('express-rate-limit');
const mongoose = require('mongoose');

const Customer = require('../models/Customer');
const Venue = require('../models/Venue');
const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { requireAdmin, signIn, signOut } = require('../middleware/adminAuth');
const { revokeSignIn } = require('../middleware/firebaseCustomerAuth');
const { sendSms } = require('../services/smsService');
const {
  reserveSlot,
  venueText,
  verificationDates,
} = require('../services/slotService');
const { assertStateEnabled } = require('../services/stateService');
const messages = require('../services/workerMessages');
const venueRoutes = require('./adminVenues');
const stateRoutes = require('./adminStates');

const router = express.Router();

const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 5,
  skipSuccessfulRequests: true,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  message: {
    error: 'too_many_requests',
    message: 'Too many failed sign-ins. Try again in 15 minutes.',
  },
});

router.post('/login', loginLimiter, (req, res) => {
  res.json({ token: signIn(req.body?.email, req.body?.password) });
});

router.use(requireAdmin);

router.post('/logout', (req, res) => {
  signOut(req);
  res.status(204).end();
});

router.get('/applications', async (req, res) => {
  const applications = await WorkerApplication.find()
    .select('-profileImage')
    .sort({ createdAt: -1 })
    .lean();
  res.json({ applications, smsConfigured: Boolean(process.env.SMSGATE_USERNAME) });
});

async function deliver(application, text) {
  const delivery = await sendSms(application.phoneNumber, text);
  application.lastMessage = { text, delivery, at: new Date() };
  await application.save();
  return application;
}

function notFound() {
  return new ApiError(404, 'application_not_found', 'Application not found.');
}

function changed() {
  return new ApiError(
    409,
    'invalid_status_change',
    'This application has already changed. Refresh the list.',
  );
}

function objectId(id) {
  if (!mongoose.isValidObjectId(id)) throw notFound();
  return id;
}

async function findApplication(id) {
  const application = await WorkerApplication.findById(objectId(id));
  if (!application) throw notFound();
  return application;
}

async function update(filter, changes) {
  const application = await WorkerApplication.findOneAndUpdate(filter, changes, {
    returnDocument: 'after',
    runValidators: true,
  });
  if (!application) throw changed();
  return application;
}

/** Changes status only if the application is still in an allowed state. */
function transition(id, allowedStatuses, changes) {
  return update(
    { _id: objectId(id), status: { $in: allowedStatuses } },
    { $set: changes },
  );
}

/** Applies to the extra works an approved worker asked to be verified for. */
function transitionRequest(id, allowedStatuses, changes) {
  return update(
    {
      _id: objectId(id),
      status: 'APPROVED',
      'workRequest.status': { $in: allowedStatuses },
    },
    changes,
  );
}

function detail(body, field, label, maxLength) {
  const value = typeof body?.[field] === 'string' ? body[field].trim() : '';
  if (!value || value.length > maxLength) {
    throw new ApiError(
      400,
      'invalid_details',
      `${label} is required (up to ${maxLength} characters).`,
    );
  }
  return value;
}

/** The works the admin ticked, out of those applied for. */
function passedWorks(body, applied) {
  const passed = Array.isArray(body?.passed) ? body.passed : [];
  if (!passed.length || !passed.every((work) => applied.includes(work))) {
    throw new ApiError(
      400,
      'invalid_details',
      'Tick at least one applied work as passed, or reject instead.',
    );
  }
  return {
    passed: applied.filter((work) => passed.includes(work)),
    failed: applied.filter((work) => !passed.includes(work)),
  };
}

// Picks up venue edits made after the slot was booked.
async function currentVenue(booking) {
  const venue = await Venue.findById(booking.venueId).lean();
  return venue
    ? { venue: venueText(venue), documents: venue.documents }
    : { venue: booking.venue, documents: booking.documents };
}

router.post('/applications/:id/initiate', async (req, res) => {
  const current = await findApplication(req.params.id);
  // Applications from before automatic allocation need the details typed in.
  const details = current.sessions?.length
    ? await currentVenue(current)
    : {
        venue: detail(req.body, 'venue', 'Venue', 300),
        time: detail(req.body, 'time', 'Time', 100),
        documents: detail(req.body, 'documents', 'Documents', 500),
      };
  const application = await transition(req.params.id, ['INITIATED', 'PENDING'], {
    status: 'PENDING',
    ...details,
  });
  res.json({ application: await deliver(application, messages.slot(application)) });
});

router.post('/applications/:id/approve', async (req, res) => {
  const current = await findApplication(req.params.id);
  const { passed, failed } = passedWorks(req.body, [...current.workTypes]);
  const application = await transition(req.params.id, ['PENDING'], {
    status: 'APPROVED',
    workTypes: passed,
    failedWorks: failed,
  });
  res.json({
    application: await deliver(application, messages.approved(application)),
  });
});

router.post('/applications/:id/reject', async (req, res) => {
  const application = await transition(req.params.id, ['INITIATED', 'PENDING'], {
    status: 'REJECTED',
    rejectionReason: detail(req.body, 'reason', 'Reason', 300),
  });
  res.json({
    application: await deliver(application, messages.rejected(application)),
  });
});

/**
 * Books a fresh slot for a worker who cannot attend, preferring the same venue.
 * The old time stays empty.
 */
async function rebook(application, booking, date) {
  if (!verificationDates().includes(date)) {
    throw new ApiError(400, 'invalid_details', 'Choose an open verification date.');
  }
  const venue = booking.venueId && (await Venue.findById(booking.venueId).lean());
  const { state, district, pinCode } = venue || application;
  await assertStateEnabled(state);
  return reserveSlot({
    state,
    district,
    pinCode,
    workTypes: [...booking.workTypes],
    verificationDate: date,
  });
}

/** Saves a new booking, freeing it again if the application has changed. */
async function saveRebooking(reservation, save) {
  try {
    return await save(reservation.booking);
  } catch (error) {
    await reservation.release();
    throw error;
  }
}

router.post('/applications/:id/reschedule', async (req, res) => {
  const current = await findApplication(req.params.id);
  if (!['INITIATED', 'PENDING'].includes(current.status)) throw changed();
  const reservation = await rebook(current, current, req.body?.date);
  const application = await saveRebooking(reservation, (booking) =>
    transition(req.params.id, ['INITIATED', 'PENDING'], {
      status: 'PENDING',
      ...booking,
    }),
  );
  res.json({ application: await deliver(application, messages.slot(application)) });
});

// The message for an approved worker's extra works.
const requestSlotMessage = ({ name, applicationNumber, workRequest }) =>
  messages.slot({ name, applicationNumber, ...workRequest.toObject() });

router.post('/applications/:id/work-request/reschedule', async (req, res) => {
  const current = await findApplication(req.params.id);
  if (current.status !== 'APPROVED' || !current.workRequest) throw changed();
  const reservation = await rebook(current, current.workRequest, req.body?.date);
  const application = await saveRebooking(reservation, (booking) =>
    transitionRequest(req.params.id, ['INITIATED', 'PENDING'], {
      $set: Object.fromEntries(
        Object.entries({ ...booking, status: 'PENDING' }).map(
          ([field, value]) => [`workRequest.${field}`, value],
        ),
      ),
    }),
  );
  res.json({
    application: await deliver(application, requestSlotMessage(application)),
  });
});

router.post('/applications/:id/work-request/initiate', async (req, res) => {
  const { workRequest } = await findApplication(req.params.id);
  if (!workRequest) throw changed();
  const venue = await currentVenue(workRequest);
  const application = await transitionRequest(
    req.params.id,
    ['INITIATED', 'PENDING'],
    {
      $set: {
        'workRequest.status': 'PENDING',
        'workRequest.venue': venue.venue,
        'workRequest.documents': venue.documents,
      },
    },
  );
  res.json({
    application: await deliver(application, requestSlotMessage(application)),
  });
});

router.post('/applications/:id/work-request/approve', async (req, res) => {
  const { workRequest } = await findApplication(req.params.id);
  if (!workRequest) throw changed();
  const { passed, failed } = passedWorks(req.body, [...workRequest.workTypes]);
  const application = await transitionRequest(req.params.id, ['PENDING'], {
    $addToSet: { workTypes: { $each: passed } },
    $unset: { workRequest: 1 },
  });
  const text = messages.worksApproved(application, passed, failed);
  res.json({ application: await deliver(application, text) });
});

router.post('/applications/:id/work-request/reject', async (req, res) => {
  const reason = detail(req.body, 'reason', 'Reason', 300);
  const { workRequest } = await findApplication(req.params.id);
  if (!workRequest) throw changed();
  const application = await transitionRequest(
    req.params.id,
    ['INITIATED', 'PENDING'],
    { $unset: { workRequest: 1 } },
  );
  const text = messages.worksRejected(
    application,
    [...workRequest.workTypes],
    reason,
  );
  res.json({ application: await deliver(application, text) });
});

router.post('/applications/:id/resend', async (req, res) => {
  const application = await findApplication(req.params.id);
  if (!application.lastMessage?.text) {
    throw new ApiError(404, 'message_not_found', 'There is no message to resend.');
  }
  res.json({
    application: await deliver(application, application.lastMessage.text),
  });
});

const ACCOUNT_ACTIONS = { hold: 'held', suspend: 'suspended', restore: 'active' };

/** Hold, suspend, restore and delete, for both kinds of account. */
function accountRoutes(path, Model, label) {
  const missing = () =>
    new ApiError(404, 'account_not_found', `${label} not found.`);
  const accountId = (id) => {
    if (!mongoose.isValidObjectId(id)) throw missing();
    return id;
  };

  router.post(`${path}/:id/account`, async (req, res) => {
    const accountStatus = ACCOUNT_ACTIONS[req.body?.action];
    if (!accountStatus) {
      throw new ApiError(400, 'invalid_details', 'Unknown account action.');
    }
    const account = await Model.findByIdAndUpdate(
      accountId(req.params.id),
      { $set: { accountStatus } },
      { returnDocument: 'after' },
    );
    if (!account) throw missing();
    res.json({ accountStatus: account.accountStatus });
  });

  router.post(`${path}/:id/delete`, async (req, res) => {
    const account = await Model.findByIdAndDelete(accountId(req.params.id));
    if (!account) throw missing();
    await revokeSignIn(account.firebaseUid);
    res.status(204).end();
  });
}

accountRoutes('/applications', WorkerApplication, 'Worker');
accountRoutes('/customers', Customer, 'Customer');

router.get('/customers', async (req, res) => {
  const customers = await Customer.find()
    .select('accountNumber name phoneNumber state district accountStatus')
    .sort({ createdAt: -1 })
    .lean();
  res.json({ customers });
});

router.use('/venues', venueRoutes);
router.use('/states', stateRoutes);

module.exports = router;
