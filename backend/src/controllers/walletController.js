const Wallet = require('../models/Wallet');

exports.getWallet = async (req, res) => {
  try {
    let wallet = await Wallet.findOne({ userId: req.userId });
    if (!wallet) {
      wallet = await Wallet.create({ userId: req.userId });
    }
    res.json({ success: true, wallet });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.allocateTokens = async (req, res) => {
  try {
    const { userId, breakfast, lunch, snacks, dinner } = req.body;
    let wallet = await Wallet.findOne({ userId });

    if (!wallet) {
      wallet = new Wallet({ userId });
    }

    if (breakfast) wallet.breakfastTokens += breakfast;
    if (lunch) wallet.lunchTokens += lunch;
    if (snacks) wallet.snacksTokens += snacks;
    if (dinner) wallet.dinnerTokens += dinner;

    await wallet.save();
    res.json({ success: true, wallet });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
