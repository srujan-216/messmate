const Redemption = require('../models/Redemption');
const Wallet = require('../models/Wallet');

exports.redeemMeal = async (req, res) => {
  try {
    const { qrCode, mealType, sessionId } = req.body;
    const userId = req.user.id;

    // QR Code can contain meal type info like "MEAL_LUNCH_20240821" or just a code
    let meal = mealType;
    if (!meal && qrCode) {
      // Try to parse meal type from QR code
      const parts = qrCode.toUpperCase().split('_');
      if (parts.length > 1) {
        const mealName = parts[1];
        if (['BREAKFAST', 'LUNCH', 'SNACKS', 'DINNER'].includes(mealName)) {
          meal = mealName;
        }
      }
    }

    // If still no meal type, assume it's embedded in QR code or use default
    if (!meal) {
      meal = 'LUNCH'; // Default to lunch
    }

    const wallet = await Wallet.findOne({ userId });
    if (!wallet) {
      return res.status(404).json({
        success: false,
        message: 'Wallet not found'
      });
    }

    const tokenField = meal.toUpperCase() + 'Tokens';
    if (!wallet[tokenField] || wallet[tokenField] <= 0) {
      return res.status(400).json({
        success: false,
        message: `No ${meal.toLowerCase()} tokens available`
      });
    }

    // Check if already redeemed today
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const alreadyRedeemed = await Redemption.findOne({
      userId,
      mealType: meal,
      createdAt: { $gte: today }
    });

    if (alreadyRedeemed) {
      return res.status(400).json({
        success: false,
        message: `Already redeemed ${meal.toLowerCase()} today`
      });
    }

    const redemption = new Redemption({
      userId,
      mealType: meal,
      qrCode,
      sessionId: sessionId || new Date().getTime().toString(),
      createdAt: new Date()
    });

    await redemption.save();

    wallet[tokenField]--;
    await wallet.save();

    const remainingTokens = wallet.breakfastTokens + wallet.lunchTokens + wallet.snacksTokens + wallet.dinnerTokens;

    res.json({
      success: true,
      message: 'Meal redeemed successfully',
      redemption,
      remainingTokens
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getRedemptions = async (req, res) => {
  try {
    const userId = req.user.id;
    const redemptions = await Redemption.find({ userId }).sort({ createdAt: -1 });
    res.json({ success: true, redemptions });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
