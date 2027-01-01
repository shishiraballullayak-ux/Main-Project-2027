const mongoose = require('mongoose');

// Must match the languages offered by the Flutter app.
const LANGUAGES = [
  'en', 'hi', 'kn', 'ml', 'ta', 'te', 'mr', 'bn', 'gu', 'pa', 'or', 'ur', 'as',
];

const customerSchema = new mongoose.Schema(
  {
    firebaseUid: {
      type: String,
      required: true,
      trim: true,
    },
    accountNumber: {
      type: String,
      required: true,
      immutable: true,
      match: /^AGR-CUS-[A-Z0-9]{6}$/,
    },
    phoneNumber: {
      type: String,
      required: true,
      trim: true,
      match: /^\+91[6-9]\d{9}$/,
    },
    name: {
      type: String,
      trim: true,
      maxlength: 100,
      default: '',
    },
    email: {
      type: String,
      trim: true,
      lowercase: true,
      maxlength: 254,
      default: '',
    },
    profileImage: {
      type: String,
      default: '',
    },
    language: {
      type: String,
      enum: LANGUAGES,
      default: 'en',
    },
    address: {
      type: String,
      trim: true,
      maxlength: 300,
      default: '',
    },
    state: {
      type: String,
      trim: true,
      maxlength: 100,
      default: '',
    },
    district: {
      type: String,
      trim: true,
      maxlength: 100,
      default: '',
    },
    location: {
      type: String,
      trim: true,
      maxlength: 150,
      default: '',
    },
    pinCode: {
      type: String,
      trim: true,
      match: /^\d{6}$/,
      default: '',
    },
    profileComplete: {
      type: Boolean,
      default: false,
    },
    role: {
      type: String,
      enum: ['customer'],
      default: 'customer',
      immutable: true,
    },
    isVerified: {
      type: Boolean,
      default: true,
    },
    accountStatus: {
      type: String,
      enum: ['active', 'held', 'suspended'],
      default: 'active',
    },
  },
  { timestamps: true },
);

customerSchema.index({ firebaseUid: 1 }, { unique: true });
customerSchema.index({ accountNumber: 1 }, { unique: true });
customerSchema.index({ phoneNumber: 1 }, { unique: true });

module.exports =
  mongoose.models.Customer || mongoose.model('Customer', customerSchema);
module.exports.LANGUAGES = LANGUAGES;
