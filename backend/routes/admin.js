const express = require('express');
const { rateLimit } = require('express-rate-limit');
const mongoose = require('mongoose');

const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { requireAdmin, signIn, signOut } = require('../middleware/adminAuth');
const { sendSms } = require('../services/smsService');
const messages = require('../services/workerMessages');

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

/** Changes status only if the application is still in an allowed state. */
async function transition(id, allowedStatuses, changes) {
  if (!mongoose.isValidObjectId(id)) {
    throw new ApiError(404, 'application_not_found', 'Application not found.');
  }
  const application = await WorkerApplication.findOneAndUpdate(
    { _id: id, status: { $in: allowedStatuses } },
    { $set: changes },
    { returnDocument: 'after', runValidators: true },
  );
  if (!application) {
    throw new ApiError(
      409,
      'invalid_status_change',
      'This application has already changed. Refresh the list.',
    );
  }
  return application;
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

router.post('/applications/:id/initiate', async (req, res) => {
  const changes = {
    status: 'PENDING',
    venue: detail(req.body, 'venue', 'Venue', 300),
    time: detail(req.body, 'time', 'Time', 100),
    documents: detail(req.body, 'documents', 'Documents', 500),
  };
  const application = await transition(
    req.params.id,
    ['INITIATED', 'PENDING'],
    changes,
  );
  res.json({ application: await deliver(application, messages.slot(application)) });
});

router.post('/applications/:id/approve', async (req, res) => {
  const application = await transition(req.params.id, ['PENDING'], {
    status: 'APPROVED',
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

router.post('/applications/:id/resend', async (req, res) => {
  const application = mongoose.isValidObjectId(req.params.id)
    ? await WorkerApplication.findById(req.params.id)
    : null;
  if (!application?.lastMessage?.text) {
    throw new ApiError(404, 'message_not_found', 'There is no message to resend.');
  }
  res.json({
    application: await deliver(application, application.lastMessage.text),
  });
});

module.exports = router;
