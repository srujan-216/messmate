const mongoose = require('mongoose');

const MenuSchema = new mongoose.Schema(
  {
    date: {
      type: Date,
      required: true,
      index: true
    },
    meals: [
      {
        type: {
          type: String,
          enum: ['BREAKFAST', 'LUNCH', 'SNACKS', 'DINNER'],
          required: true
        },
        description: String,
        available: { type: Boolean, default: true }
      }
    ],
    createdBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    }
  },
  { timestamps: true }
);

module.exports = mongoose.model('Menu', MenuSchema);
