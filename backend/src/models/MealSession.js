const mongoose = require('mongoose');

const MealSessionSchema = new mongoose.Schema(
  {
    mealType: {
      type: String,
      enum: ['BREAKFAST', 'LUNCH', 'SNACKS', 'DINNER'],
      required: true
    },
    date: {
      type: Date,
      required: true,
      index: true
    },
    startTime: {
      type: Date,
      default: Date.now
    },
    endTime: Date,
    isActive: {
      type: Boolean,
      default: true
    },
    qrCode: String, // Unique QR code for this meal session
    totalRedeemed: {
      type: Number,
      default: 0
    },
    startedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    }
  },
  { timestamps: true }
);

module.exports = mongoose.model('MealSession', MealSessionSchema);
