const { ApiError } = require('../errors');
const { validateCustomerProfileInput } = require('./customerAccountService');
const { profileImageDataUrl } = require('./profileImage');

// Work types are not editable here: only verification can add them.
function validateWorkerProfile(body) {
  const profile = validateCustomerProfileInput({
    ...body,
    location: body?.city,
  });
  const { location, profileComplete, ...updates } = profile;
  updates.city = location;
  const image = profileImageDataUrl(body.profileImage);
  if (image !== undefined) updates.profileImage = image;
  return updates;
}

function validateAvailability(body, now = new Date()) {
  const date = body?.date;
  const today = new Date(now.getTime() + 5.5 * 60 * 60 * 1000).toISOString().slice(0, 10);
  if (typeof date !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(date) ||
      Number.isNaN(Date.parse(`${date}T00:00:00Z`)) ||
      new Date(`${date}T00:00:00Z`).toISOString().slice(0, 10) !== date ||
      date < today || typeof body.available !== 'boolean') {
    throw new ApiError(400, 'invalid_availability', 'Choose today or a valid future date.');
  }
  return { date, available: body.available };
}

module.exports = { validateWorkerProfile, validateAvailability };
