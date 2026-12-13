const express = require('express');

const Customer = require('../models/Customer');
const { ApiError } = require('../errors');
const { requireFirebaseCustomer } = require('../middleware/firebaseCustomerAuth');
const { requireActiveCustomer } = require('../middleware/requireActiveCustomer');
const {
  findOrCreateCustomer,
  isProfileComplete,
  normalizeVerifiedPhoneNumber,
} = require('../services/customerAccountService');

const router = express.Router();

function serializeCustomer(customer) {
  return {
    id: customer._id.toString(),
    firebaseUid: customer.firebaseUid,
    accountNumber: customer.accountNumber,
    phoneNumber: customer.phoneNumber,
    name: customer.name,
    profileImage: customer.profileImage,
    address: customer.address,
    state: customer.state,
    district: customer.district,
    location: customer.location,
    role: customer.role,
    isVerified: customer.isVerified,
    accountStatus: customer.accountStatus,
    createdAt: customer.createdAt,
    updatedAt: customer.updatedAt,
  };
}

function customerResponse(customer) {
  return {
    customer: serializeCustomer(customer),
    needsProfileSetup: !isProfileComplete(customer),
  };
}

function profileText(body, field, maxLength) {
  const value = body[field];
  if (typeof value !== 'string') {
    throw new ApiError(400, 'invalid_profile', `${field} is required.`);
  }
  const trimmed = value.trim();
  if (!trimmed || trimmed.length > maxLength) {
    throw new ApiError(
      400,
      'invalid_profile',
      `${field} must be between 1 and ${maxLength} characters.`,
    );
  }
  return trimmed;
}

function profileImageUrl(value) {
  if (value === undefined) return undefined;
  if (value === null || value === '') return '';
  if (typeof value !== 'string') {
    throw new ApiError(400, 'invalid_profile_image', 'Profile image URL is invalid.');
  }
  let parsed;
  try {
    parsed = new URL(value);
  } catch {
    throw new ApiError(400, 'invalid_profile_image', 'Profile image URL is invalid.');
  }
  if (
    parsed.protocol !== 'https:' ||
    parsed.hostname !== 'firebasestorage.googleapis.com'
  ) {
    throw new ApiError(
      400,
      'invalid_profile_image',
      'Profile image must be stored in AgriHire Firebase Storage.',
    );
  }
  return parsed.toString();
}

router.post('/session', requireFirebaseCustomer, async (req, res) => {
  const phoneNumber = normalizeVerifiedPhoneNumber(
    req.firebaseCustomer.phoneNumber,
  );
  const customer = await findOrCreateCustomer({
    firebaseUid: req.firebaseCustomer.uid,
    phoneNumber,
  });
  if (customer.accountStatus !== 'active') {
    return res.status(403).json({
      error: 'customer_suspended',
      message: 'This customer account is suspended.',
    });
  }
  return res.json(customerResponse(customer));
});

router.get('/me', requireFirebaseCustomer, requireActiveCustomer, (req, res) => {
  res.json(customerResponse(req.customer));
});

router.put(
  '/profile',
  requireFirebaseCustomer,
  requireActiveCustomer,
  async (req, res) => {
    const updates = {
      name: profileText(req.body, 'name', 100),
      address: profileText(req.body, 'address', 300),
      state: profileText(req.body, 'state', 100),
      district: profileText(req.body, 'district', 100),
      location: profileText(req.body, 'location', 150),
    };
    const imageUrl = profileImageUrl(req.body.profileImage);
    if (imageUrl !== undefined) updates.profileImage = imageUrl;

    const customer = await Customer.findByIdAndUpdate(
      req.customer._id,
      { $set: updates },
      { new: true, runValidators: true },
    );
    return res.json(customerResponse(customer));
  },
);

module.exports = router;
