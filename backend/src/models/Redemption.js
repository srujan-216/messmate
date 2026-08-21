const mongoose = require('mongoose');

const RedemptionSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  mealType: { type: String, enum: ['breakfast', 'lunch', 'snacks', 'dinner'], required: true },
  qrCode: String,
  redemptionTime: { type: Date, default: Date.now },
  sessionId: String
});

module.exports = mongoose.model('Redemption', RedemptionSchema);
