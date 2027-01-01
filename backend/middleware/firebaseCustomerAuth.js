const {
  applicationDefault,
  cert,
  getApps,
  initializeApp,
} = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

const { ApiError } = require('../errors');

const APP_NAME = 'agrihire-customer-api';
const INVALID_TOKEN_CODES = new Set([
  'auth/argument-error',
  'auth/id-token-expired',
  'auth/id-token-revoked',
  'auth/invalid-id-token',
  'auth/user-not-found',
  'auth/user-disabled',
]);

function getFirebaseAdminAuth() {
  const existingApp = getApps().find((app) => app.name === APP_NAME);
  if (existingApp) return getAuth(existingApp);

  const projectId = process.env.FIREBASE_PROJECT_ID;
  if (!projectId) {
    throw new ApiError(
      503,
      'firebase_admin_not_configured',
      'Firebase Admin is not configured on the API server.',
    );
  }

  let credential;
  const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (serviceAccountJson) {
    let serviceAccount;
    try {
      serviceAccount = JSON.parse(serviceAccountJson);
    } catch {
      throw new ApiError(
        503,
        'firebase_admin_credentials_invalid',
        'Firebase Admin credentials are not valid JSON.',
      );
    }
    credential = cert(serviceAccount);
  } else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    credential = applicationDefault();
  } else {
    throw new ApiError(
      503,
      'firebase_admin_credentials_missing',
      'Configure GOOGLE_APPLICATION_CREDENTIALS or FIREBASE_SERVICE_ACCOUNT_JSON.',
    );
  }

  return getAuth(initializeApp({ credential, projectId }, APP_NAME));
}

async function requireFirebaseCustomer(req, res, next) {
  const authorization = req.get('authorization') || '';
  const match = /^Bearer\s+(\S+)$/i.exec(authorization);
  if (!match) {
    return res.status(401).json({
      error: 'authentication_required',
      message: 'A Firebase ID token is required.',
    });
  }

  let decodedToken;
  try {
    decodedToken = await getFirebaseAdminAuth().verifyIdToken(match[1], true);
  } catch (error) {
    if (error instanceof ApiError) return next(error);
    if (INVALID_TOKEN_CODES.has(error.code)) {
      return res.status(401).json({
        error: 'invalid_firebase_token',
        message: 'Your sign-in has expired. Please verify your number again.',
      });
    }
    console.error(
      'Firebase token verification unavailable:',
      error.code || error.name || 'unknown error',
    );
    return res.status(503).json({
      error: 'authentication_unavailable',
      message: 'Authentication is temporarily unavailable. Please retry.',
    });
  }

  if (
    !decodedToken.uid ||
    !decodedToken.phone_number ||
    decodedToken.firebase?.sign_in_provider !== 'phone'
  ) {
    return res.status(401).json({
      error: 'verified_phone_required',
      message: 'A phone-verified Firebase sign-in is required.',
    });
  }

  req.firebaseCustomer = {
    uid: decodedToken.uid,
    phoneNumber: decodedToken.phone_number,
  };
  return next();
}

/** Signs a deleted account out. Failure must not stop the deletion. */
async function revokeSignIn(uid) {
  if (!uid) return;
  try {
    await getFirebaseAdminAuth().revokeRefreshTokens(uid);
  } catch (error) {
    console.error('Could not revoke a sign-in:', error.code || error.name);
  }
}

module.exports = { requireFirebaseCustomer, revokeSignIn };
