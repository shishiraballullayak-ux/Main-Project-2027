const Customer = require('../models/Customer');
const { ApiError } = require('../errors');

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
    if (customer.accountStatus !== 'active') {
      throw new ApiError(
        403,
        'customer_suspended',
        'This customer account is suspended.',
      );
    }
    req.customer = customer;
    return next();
  } catch (error) {
    return next(error);
  }
}

module.exports = { requireActiveCustomer };
