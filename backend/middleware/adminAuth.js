const { createHash, randomBytes, timingSafeEqual } = require('node:crypto');

const { ApiError } = require('../errors');

const SESSION_MS = 8 * 60 * 60 * 1000;
// Kept in memory, so a server restart signs the admin out.
const sessions = new Map();

const digest = (value) => createHash('sha256').update(String(value)).digest();
const matches = (a, b) => timingSafeEqual(digest(a), digest(b));

function signIn(email, password) {
  const { ADMIN_EMAIL, ADMIN_PASSWORD } = process.env;
  if (!ADMIN_EMAIL || !ADMIN_PASSWORD) {
    throw new ApiError(
      503,
      'admin_not_configured',
      'Set ADMIN_EMAIL and ADMIN_PASSWORD on the API server.',
    );
  }
  const emailMatches = matches(
    String(email ?? '').trim().toLowerCase(),
    ADMIN_EMAIL.trim().toLowerCase(),
  );
  const passwordMatches = matches(password ?? '', ADMIN_PASSWORD);
  if (!emailMatches || !passwordMatches) {
    throw new ApiError(401, 'invalid_credentials', 'Wrong email or password.');
  }
  const token = randomBytes(32).toString('hex');
  sessions.set(token, Date.now() + SESSION_MS);
  return token;
}

function bearerToken(req) {
  return /^Bearer\s+(\S+)$/i.exec(req.get('authorization') || '')?.[1];
}

function signOut(req) {
  sessions.delete(bearerToken(req));
}

function requireAdmin(req, res, next) {
  const token = bearerToken(req);
  const expiresAt = sessions.get(token);
  if (!expiresAt || expiresAt < Date.now()) {
    sessions.delete(token);
    throw new ApiError(401, 'admin_sign_in_required', 'Sign in as admin.');
  }
  return next();
}

module.exports = { requireAdmin, signIn, signOut };
