const mongoose = require('mongoose');

const WalletSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  breakfastTokens: { type: Number, default: 0 },
  lunchTokens: { type: Number, default: 0 },
  snacksTokens: { type: Number, default: 0 },
  dinnerTokens: { type: Number, default: 0 },
  updatedAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('Wallet', WalletSchema);
