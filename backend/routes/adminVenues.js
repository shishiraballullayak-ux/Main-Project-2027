const express = require('express');
const mongoose = require('mongoose');

const Venue = require('../models/Venue');
const WorkerApplication = require('../models/WorkerApplication');
const { ApiError } = require('../errors');
const { states } = require('../public/admin/districts.json');

const { VENUES_PER_DISTRICT } = Venue;

// Mounted behind the admin sign-in.
const router = express.Router();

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

function venueDetails(body) {
  const pinCode = detail(body, 'pinCode', 'PIN code', 6);
  if (!/^\d{6}$/.test(pinCode)) {
    throw new ApiError(400, 'invalid_details', 'PIN code must be six digits.');
  }
  return {
    name: detail(body, 'name', 'Venue name', 120),
    address: detail(body, 'address', 'Address', 300),
    pinCode,
    documents: detail(body, 'documents', 'Documents', 500),
  };
}

function venueId(id) {
  if (!mongoose.isValidObjectId(id)) throw venueNotFound();
  return id;
}

function venueNotFound() {
  return new ApiError(404, 'venue_not_found', 'Venue not found.');
}

router.get('/', async (req, res) => {
  const venues = await Venue.find()
    .sort({ state: 1, district: 1, name: 1 })
    .lean();
  res.json({ venues });
});

router.post('/', async (req, res) => {
  const state = detail(req.body, 'state', 'State', 100);
  const district = detail(req.body, 'district', 'District', 100);
  const known = states
    .find((item) => item.name === state)
    ?.districts.some((item) => item.name === district);
  if (!known) {
    throw new ApiError(400, 'invalid_details', 'Choose a district from the list.');
  }
  const details = venueDetails(req.body);
  if ((await Venue.countDocuments({ state, district })) >= VENUES_PER_DISTRICT) {
    throw new ApiError(
      409,
      'district_full',
      `${district} already has ${VENUES_PER_DISTRICT} venues.`,
    );
  }
  const venue = await Venue.create({ state, district, ...details });
  res.status(201).json({ venue });
});

// The district stays the same: its bookings belong to this venue.
router.post('/:id', async (req, res) => {
  const venue = await Venue.findByIdAndUpdate(
    venueId(req.params.id),
    { $set: venueDetails(req.body) },
    { returnDocument: 'after', runValidators: true },
  );
  if (!venue) throw venueNotFound();
  res.json({ venue });
});

router.post('/:id/delete', async (req, res) => {
  const id = venueId(req.params.id);
  const booked = await WorkerApplication.exists({
    $or: [
      { venueId: id, status: { $in: ['INITIATED', 'PENDING'] } },
      { 'workRequest.venueId': id },
    ],
  });
  if (booked) {
    throw new ApiError(
      409,
      'venue_in_use',
      'Workers are waiting to be verified here. Approve or reject them first.',
    );
  }
  if (!(await Venue.findByIdAndDelete(id))) throw venueNotFound();
  res.status(204).end();
});

module.exports = router;
