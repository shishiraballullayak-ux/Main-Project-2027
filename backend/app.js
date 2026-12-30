const cors = require('cors');
const express = require('express');
const helmet = require('helmet');
const mongoose = require('mongoose');

const customerRoutes = require('./routes/customer');
const { ApiError } = require('./errors');

const app = express();

app.use(helmet());
app.use(cors());
// The profile update carries the photo, so it needs a larger body limit.
app.use('/api/customer/profile', express.json({ limit: '1mb' }));
app.use(express.json({ limit: '32kb' }));

app.get('/health', (request, response) => {
  response.json({ status: 'ok' });
});

app.use('/api/customer', customerRoutes);

app.use((request, response) => {
  response.status(404).json({
    error: 'not_found',
    message: 'The requested API route does not exist.',
  });
});

app.use((error, request, response, next) => {
  if (response.headersSent) return next(error);

  if (error instanceof ApiError) {
    return response.status(error.statusCode).json({
      error: error.code,
      message: error.message,
    });
  }
  if (error instanceof mongoose.Error.ValidationError) {
    return response.status(400).json({
      error: 'invalid_request',
      message: 'The submitted customer data is invalid.',
    });
  }
  if (error.code === 11000) {
    return response.status(409).json({
      error: 'duplicate_customer_data',
      message: 'This customer data is already in use.',
    });
  }

  console.error('API request failed:', error.code || error.name || 'unknown error');
  return response.status(500).json({
    error: 'internal_error',
    message: 'The request could not be completed.',
  });
});

module.exports = app;
