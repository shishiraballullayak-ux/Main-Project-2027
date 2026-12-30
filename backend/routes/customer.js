const express = require('express');

const Customer = require('../models/Customer');
const { ApiError } = require('../errors');
const { requireFirebaseCustomer } = require('../middleware/firebaseCustomerAuth');
const { requireActiveCustomer } = require('../middleware/requireActiveCustomer');
const {
  findOrCreateCustomer,
  isProfileComplete,
  normalizeVerifiedPhoneNumber,
  validateCustomerProfileInput,
} = require('../services/customerAccountService');

const router = express.Router();

function serializeCustomer(customer) {
  return {
    id: customer._id.toString(),
    firebaseUid: customer.firebaseUid,
    accountNumber: customer.accountNumber,
    phoneNumber: customer.phoneNumber,
    name: customer.name,
    email: customer.email,
    profileImage: customer.profileImage,
    language: customer.language,
    address: customer.address,
    state: customer.state,
    district: customer.district,
    location: customer.location,
    pinCode: customer.pinCode,
    profileComplete: isProfileComplete(customer),
    role: customer.role,
    isVerified: customer.isVerified,
    accountStatus: customer.accountStatus,
    createdAt: customer.createdAt,
    updatedAt: customer.updatedAt,
  };
}

function customerResponse(customer, isNewCustomer = false) {
  return {
    customer: serializeCustomer(customer),
    needsProfileSetup: !isProfileComplete(customer),
    isNewCustomer,
  };
}

// Must stay within the limit enforced by the Flutter app.
const MAX_PROFILE_IMAGE_BYTES = 700 * 1024;

function profileImageDataUrl(value) {
  if (value === undefined) return undefined;
  if (value === null || value === '') return '';
  const match =
    typeof value === 'string' &&
    /^data:image\/(?:jpeg|png|webp);base64,([A-Za-z0-9+/]+={0,2})$/.exec(value);
  if (!match) {
    throw new ApiError(
      400,
      'invalid_profile_image',
      'Profile photo must be a JPG, PNG, or WebP image.',
    );
  }
  if (Buffer.byteLength(match[1], 'base64') > MAX_PROFILE_IMAGE_BYTES) {
    throw new ApiError(400, 'invalid_profile_image', 'Profile photo is too large.');
  }
  return value;
}

router.post('/session', requireFirebaseCustomer, async (req, res) => {
  const phoneNumber = normalizeVerifiedPhoneNumber(
    req.firebaseCustomer.phoneNumber,
  );
  const { customer, isNewCustomer } = await findOrCreateCustomer({
    firebaseUid: req.firebaseCustomer.uid,
    phoneNumber,
  });
  if (customer.accountStatus !== 'active') {
    return res.status(403).json({
      error: 'customer_suspended',
      message: 'This customer account is suspended.',
    });
  }
  return res.json(customerResponse(customer, isNewCustomer));
});

router.get('/me', requireFirebaseCustomer, requireActiveCustomer, (req, res) => {
  res.json(customerResponse(req.customer));
});

router.put(
  '/profile',
  requireFirebaseCustomer,
  requireActiveCustomer,
  async (req, res) => {
    const updates = validateCustomerProfileInput(req.body);
    // An omitted email is kept; an empty one clears it.
    if (req.body.email === undefined) delete updates.email;
    const profileImage = profileImageDataUrl(req.body.profileImage);
    if (profileImage !== undefined) updates.profileImage = profileImage;

    const customer = await Customer.findByIdAndUpdate(
      req.customer._id,
      { $set: updates },
      { returnDocument: 'after', runValidators: true },
    );
    return res.json(customerResponse(customer));
  },
);

router.put(
  '/language',
  requireFirebaseCustomer,
  requireActiveCustomer,
  async (req, res) => {
    const language = req.body?.language;
    if (!Customer.LANGUAGES.includes(language)) {
      throw new ApiError(400, 'invalid_language', 'This language is not supported.');
    }
    const customer = await Customer.findByIdAndUpdate(
      req.customer._id,
      { $set: { language } },
      { returnDocument: 'after', runValidators: true },
    );
    return res.json(customerResponse(customer));
  },
);

module.exports = router;
