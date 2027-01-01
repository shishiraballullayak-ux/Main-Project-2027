require('dotenv').config();

const mongoose = require('mongoose');
const app = require('./app');
const Customer = require('./models/Customer');
const WorkerApplication = require('./models/WorkerApplication');
const { connectWithRetry } = require('./services/mongoConnection');
const { prepareSlotData } = require('./services/slotService');

const port = Number(process.env.PORT) || 3000;
const mongoUri = process.env.MONGODB_URI;

if (!mongoUri) {
  throw new Error('MONGODB_URI is required. Set it in backend/.env.');
}

async function start() {
  await connectWithRetry(() =>
    mongoose.connect(mongoUri, { serverSelectionTimeoutMS: 10000 }),
  );
  await Customer.init();
  await prepareSlotData(WorkerApplication);
  app.listen(port, () => {
    console.log(`Agri Hire API listening on port ${port}`);
  });
}

if (require.main === module) {
  start().catch((error) => {
    console.error('Failed to start Agri Hire API:', error.code || error.name);
    process.exitCode = 1;
  });
}

module.exports = { app, start };
