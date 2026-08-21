const MealSession = require('../models/MealSession');
const Redemption = require('../models/Redemption');
const { v4: uuidv4 } = require('uuid');

// Start a new meal service session (Admin)
exports.startMealSession = async (req, res) => {
  try {
    const { mealType } = req.body;
    const userId = req.userId;

    if (!['BREAKFAST', 'LUNCH', 'SNACKS', 'DINNER'].includes(mealType)) {
      return res.status(400).json({ success: false, message: 'Invalid meal type' });
    }

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    // Check if session already active
    const existingSession = await MealSession.findOne({
      mealType,
      date: { $gte: today },
      isActive: true
    });

    if (existingSession) {
      return res.json({
        success: true,
        message: 'Session already active',
        session: existingSession
      });
    }

    const qrCode = `MEAL_${mealType}_${Date.now()}_${uuidv4().substring(0, 8)}`;

    const session = new MealSession({
      mealType,
      date: today,
      qrCode,
      startedBy: userId,
      isActive: true
    });

    await session.save();

    res.json({
      success: true,
      message: 'Meal session started',
      session,
      qrCode
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get current active meal session
exports.getCurrentMealSession = async (req, res) => {
  try {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const session = await MealSession.findOne({
      date: { $gte: today },
      isActive: true
    })
      .populate('startedBy', 'name email')
      .exec();

    if (!session) {
      return res.json({
        success: true,
        message: 'No active session',
        session: null
      });
    }

    res.json({ success: true, session });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get meal session by ID or type
exports.getMealSession = async (req, res) => {
  try {
    const { sessionId } = req.params;

    const session = await MealSession.findById(sessionId)
      .populate('startedBy', 'name email')
      .exec();

    if (!session) {
      return res.status(404).json({ success: false, message: 'Session not found' });
    }

    // Get redemption count for this session
    const redemptionCount = await Redemption.countDocuments({
      sessionId
    });

    res.json({
      success: true,
      session: {
        ...session.toObject(),
        totalRedeemed: redemptionCount
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// End meal session (Admin)
exports.endMealSession = async (req, res) => {
  try {
    const { sessionId } = req.params;

    const session = await MealSession.findById(sessionId);
    if (!session) {
      return res.status(404).json({ success: false, message: 'Session not found' });
    }

    session.isActive = false;
    session.endTime = new Date();
    await session.save();

    const redemptionCount = await Redemption.countDocuments({
      _id: session._id
    });

    res.json({
      success: true,
      message: 'Meal session ended',
      session,
      totalRedeemed: redemptionCount
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get meal redemption history
exports.getMealHistory = async (req, res) => {
  try {
    const userId = req.userId;
    const { limit = 50, offset = 0 } = req.query;

    const redemptions = await Redemption.find({ userId })
      .sort({ createdAt: -1 })
      .limit(parseInt(limit))
      .skip(parseInt(offset));

    const total = await Redemption.countDocuments({ userId });

    res.json({
      success: true,
      redemptions,
      total,
      limit: parseInt(limit),
      offset: parseInt(offset)
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Admin: Get all meal sessions
exports.getAllMealSessions = async (req, res) => {
  try {
    const { date, mealType } = req.query;
    let filter = {};

    if (date) {
      const targetDate = new Date(date);
      targetDate.setHours(0, 0, 0, 0);
      const nextDate = new Date(targetDate);
      nextDate.setDate(nextDate.getDate() + 1);

      filter.date = { $gte: targetDate, $lt: nextDate };
    }

    if (mealType) {
      filter.mealType = mealType;
    }

    const sessions = await MealSession.find(filter)
      .populate('startedBy', 'userId name email')
      .sort({ date: -1, startTime: -1 });

    // Get redemption counts
    const sessionsWithCounts = await Promise.all(
      sessions.map(async (session) => {
        const count = await Redemption.countDocuments({
          mealType: session.mealType,
          createdAt: { $gte: session.startTime, $lte: session.endTime || new Date() }
        });
        return {
          ...session.toObject(),
          totalRedeemed: count
        };
      })
    );

    res.json({ success: true, sessions: sessionsWithCounts });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Admin: Get meal session report
exports.getMealSessionReport = async (req, res) => {
  try {
    const { sessionId } = req.params;

    const session = await MealSession.findById(sessionId)
      .populate('startedBy', 'userId name email')
      .exec();

    if (!session) {
      return res.status(404).json({ success: false, message: 'Session not found' });
    }

    const redemptions = await Redemption.find({
      mealType: session.mealType,
      createdAt: { $gte: session.startTime, $lte: session.endTime || new Date() }
    })
      .populate('userId', 'userId email fullName')
      .lean();

    res.json({
      success: true,
      session,
      redemptions,
      summary: {
        totalRedeemed: redemptions.length,
        mealType: session.mealType,
        duration: session.endTime
          ? Math.round((session.endTime - session.startTime) / 60000) + ' minutes'
          : 'In Progress'
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get meal session by QR code
exports.getMealSessionByQR = async (req, res) => {
  try {
    const { qrCode } = req.params;

    const session = await MealSession.findOne({ qrCode })
      .populate('startedBy', 'userId name email')
      .exec();

    if (!session) {
      return res.status(404).json({ success: false, message: 'Invalid QR code' });
    }

    res.json({ success: true, session });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
