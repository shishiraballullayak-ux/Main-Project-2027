const Customer = require('../models/Customer');
const { ApiError } = require('../errors');
const { assertStateEnabled } = require('../services/stateService');

async function requireActiveCustomer(req, res, next) {
  try {
    const customer = await Customer.findOne({
      firebaseUid: req.firebaseCustomer.uid,
    });
    if (!customer) {
      return res.status(404).json({
        error: 'customer_not_found',
        message: 'Complete customer sign-in before accessing this account.',
      });
    }
    if (customer.accountStatus === 'suspended') {
      throw new ApiError(
        403,
        'customer_suspended',
        'This customer account is suspended.',
      );
    }
    // A held account can be viewed but not changed.
    if (customer.accountStatus === 'held' && req.method !== 'GET') {
      throw new ApiError(
        403,
        'account_on_hold',
        'Your account is on hold, so changes are not allowed.',
      );
    }
    await assertStateEnabled(customer.state);
    req.customer = customer;
    return next();
  } catch (error) {
    return next(error);
  }
}

module.exports = { requireActiveCustomer };
