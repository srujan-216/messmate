const mongoose = require('mongoose');

const RedemptionSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    mealType: {
      type: String,
      enum: ['BREAKFAST', 'breakfast', 'LUNCH', 'lunch', 'SNACKS', 'snacks', 'DINNER', 'dinner'],
      required: true
    },
    qrCode: String,
    redemptionTime: { type: Date, default: Date.now },
    sessionId: String
  },
  { timestamps: true } // Adds createdAt and updatedAt automatically
);

module.exports = mongoose.model('Redemption', RedemptionSchema);
