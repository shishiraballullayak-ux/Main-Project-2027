const { ApiError } = require('../errors');

const MAX_PROFILE_IMAGE_BYTES = 700 * 1024;

function profileImageDataUrl(value) {
  if (value === undefined) return undefined;
  if (value === null || value === '') return '';
  const match =
    typeof value === 'string' &&
    /^data:image\/(?:jpeg|png|webp);base64,([A-Za-z0-9+/]+={0,2})$/.exec(value);
  if (!match) {
    throw new ApiError(400, 'invalid_profile_image', 'Profile photo must be a JPG, PNG, or WebP image.');
  }
  if (Buffer.byteLength(match[1], 'base64') > MAX_PROFILE_IMAGE_BYTES) {
    throw new ApiError(400, 'invalid_profile_image', 'Profile photo is too large.');
  }
  return value;
}

module.exports = { profileImageDataUrl };
