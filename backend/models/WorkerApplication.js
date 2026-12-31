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
const SLOTS_PER_DAY = 20;

const text = (maxlength, required = true) => ({
  type: String,
  trim: true,
  maxlength,
  ...(required ? { required: true } : { default: '' }),
});

const workerApplicationSchema = new mongoose.Schema(
  {
    applicationNumber: {
      type: String,
      required: true,
      match: /^AGR-WRK-[A-Z0-9]{6}$/,
    },
    name: text(100),
    phoneNumber: { type: String, required: true, match: /^\+91[6-9]\d{9}$/ },
    email: { ...text(254, false), lowercase: true },
    age: { type: Number, required: true, min: 18, max: 65 },
    state: text(100),
    district: text(100),
    workTypes: {
      type: [{ type: String, enum: WORK_TYPES }],
      validate: (value) => value.length > 0,
    },
    verificationDate: {
      type: String,
      required: true,
      match: /^\d{4}-\d{2}-\d{2}$/,
    },
    slotNumber: { type: Number, required: true, min: 1, max: SLOTS_PER_DAY },
    status: { type: String, enum: STATUSES, default: 'INITIATED' },
    venue: text(300, false),
    time: text(100, false),
    documents: text(500, false),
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
// Enforces the daily limit even when many workers submit at once.
workerApplicationSchema.index(
  { verificationDate: 1, slotNumber: 1 },
  { unique: true },
);

module.exports =
  mongoose.models.WorkerApplication ||
  mongoose.model('WorkerApplication', workerApplicationSchema);
module.exports.WORK_TYPES = WORK_TYPES;
module.exports.STATUSES = STATUSES;
module.exports.SLOTS_PER_DAY = SLOTS_PER_DAY;
