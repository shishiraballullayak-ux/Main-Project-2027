const mongoose = require('mongoose');

// How many 20-minute slots of one venue's day are taken. It only grows, so time
// left by a rejected or deleted worker stays empty.
const venueDaySchema = new mongoose.Schema({
  venueId: { type: mongoose.Schema.Types.ObjectId, required: true },
  date: { type: String, required: true },
  used: { type: Number, required: true, default: 0 },
});

venueDaySchema.index({ venueId: 1, date: 1 }, { unique: true });

module.exports =
  mongoose.models.VenueDay || mongoose.model('VenueDay', venueDaySchema);
