const mongoose = require('mongoose');

// A single document listing the states where AgriHire operates.
const stateSettingsSchema = new mongoose.Schema({
  _id: String,
  enabled: [String],
});

module.exports =
  mongoose.models.StateSettings ||
  mongoose.model('StateSettings', stateSettingsSchema);
