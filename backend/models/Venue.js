const mongoose = require('mongoose');

const VENUES_PER_DISTRICT = 3;

const text = (maxlength) => ({
  type: String,
  trim: true,
  required: true,
  maxlength,
});

const venueSchema = new mongoose.Schema(
  {
    state: text(100),
    district: text(100),
    name: text(120),
    address: text(300),
    pinCode: { type: String, required: true, match: /^\d{6}$/ },
    documents: text(500),
  },
  { timestamps: true },
);

venueSchema.index({ state: 1, district: 1 });

module.exports = mongoose.models.Venue || mongoose.model('Venue', venueSchema);
module.exports.VENUES_PER_DISTRICT = VENUES_PER_DISTRICT;
