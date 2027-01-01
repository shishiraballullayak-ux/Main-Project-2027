const mongoose = require('mongoose');

const WORK_TYPES = [
  'Ploughing',
  'Sowing / Planting',
  'Weeding',
  'Harvesting',
  'Pesticide / Fertilizer Spraying',
  'Irrigation',
  'Coconut / Arecanut Climbing',
  'Gardening',
];

// INITIATED: submitted. PENDING: slot message sent, awaiting verification.
const STATUSES = ['INITIATED', 'PENDING', 'APPROVED', 'REJECTED'];
// Set by admin. Held accounts are read-only; suspended ones cannot be used.
const ACCOUNT_STATUSES = ['active', 'held', 'suspended'];

const text = (maxlength, required = true) => ({
  type: String,
  trim: true,
  maxlength,
  ...(required ? { required: true } : { default: '' }),
});

// Filled by the automatic slot allocation.
const bookingFields = () => ({
  venueId: { type: mongoose.Schema.Types.ObjectId },
  venue: text(500, false),
  time: text(100, false),
  documents: text(500, false),
  sessions: {
    type: [{ _id: false, workType: String, start: String, end: String }],
    default: [],
  },
});

// An approved worker's application to be verified for more works.
const workRequestSchema = new mongoose.Schema(
  {
    workTypes: [{ type: String, enum: WORK_TYPES }],
    verificationDate: { type: String, required: true },
    status: { type: String, enum: ['INITIATED', 'PENDING'], required: true },
    ...bookingFields(),
  },
  { _id: false },
);

const workerApplicationSchema = new mongoose.Schema(
  {
    applicationNumber: {
      type: String,
      required: true,
      match: /^AGR-WRK-[A-Z0-9]{6}$/,
    },
    name: text(100),
    phoneNumber: { type: String, required: true, match: /^\+91[6-9]\d{9}$/ },
    firebaseUid: { type: String, default: undefined },
    email: { ...text(254, false), lowercase: true },
    age: { type: Number, required: true, min: 18, max: 65 },
    state: text(100),
    district: text(100),
    city: text(150, false),
    address: text(300, false),
    pinCode: { type: String, default: '', match: /^$|^\d{6}$/ },
    profileImage: { type: String, default: '' },
    language: { type: String, enum: require('./Customer').LANGUAGES, default: 'en' },
    availableDates: { type: [String], default: [] },
    accountStatus: { type: String, enum: ACCOUNT_STATUSES, default: 'active' },
    // The applied works until approval, then only the verified ones.
    workTypes: {
      type: [{ type: String, enum: WORK_TYPES }],
      validate: (value) => value.length > 0,
    },
    verificationDate: {
      type: String,
      required: true,
      match: /^\d{4}-\d{2}-\d{2}$/,
    },
    // Only on applications made before automatic time slots.
    slotNumber: { type: Number },
    status: { type: String, enum: STATUSES, default: 'INITIATED' },
    ...bookingFields(),
    failedWorks: { type: [String], default: [] },
    workRequest: { type: workRequestSchema, default: undefined },
    rejectionReason: text(300, false),
    lastMessage: {
      text: String,
      delivery: { type: String, enum: ['queued', 'failed', 'manual'] },
      at: Date,
    },
  },
  { timestamps: true },
);

workerApplicationSchema.index({ applicationNumber: 1 }, { unique: true });
workerApplicationSchema.index({ phoneNumber: 1 }, { unique: true });
workerApplicationSchema.index({ firebaseUid: 1 }, { unique: true, sparse: true });

module.exports =
  mongoose.models.WorkerApplication ||
  mongoose.model('WorkerApplication', workerApplicationSchema);
module.exports.WORK_TYPES = WORK_TYPES;
module.exports.STATUSES = STATUSES;
module.exports.ACCOUNT_STATUSES = ACCOUNT_STATUSES;
