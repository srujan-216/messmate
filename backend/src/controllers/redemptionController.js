const Redemption = require('../models/Redemption');
const Wallet = require('../models/Wallet');

exports.redeemMeal = async (req, res) => {
  try {
    const { mealType, sessionId } = req.body;
    const wallet = await Wallet.findOne({ userId: req.userId });

    const tokenField = mealType + 'Tokens';
    if (wallet[tokenField] <= 0) {
      return res.status(400).json({
        success: false,
        message: 'No tokens available for this meal'
      });
    }

    const redemption = new Redemption({
      userId: req.userId,
      mealType,
      sessionId,
      redemptionTime: new Date()
    });

    await redemption.save();

    wallet[tokenField]--;
    await wallet.save();

    res.json({
      success: true,
      message: 'Meal redeemed successfully',
      redemption
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getRedemptions = async (req, res) => {
  try {
    const redemptions = await Redemption.find({ userId: req.userId });
    res.json({ success: true, redemptions });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
