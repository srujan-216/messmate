const Booking = require('../models/Booking');
const Redemption = require('../models/Redemption');
const User = require('../models/User');
const Wallet = require('../models/Wallet');

// Daily summary report
exports.getDailySummary = async (req, res) => {
  try {
    const { date } = req.query;
    const targetDate = new Date(date);
    targetDate.setHours(0, 0, 0, 0);

    const nextDate = new Date(targetDate);
    nextDate.setDate(nextDate.getDate() + 1);

    const bookings = await Booking.countDocuments({
      date: { $gte: targetDate, $lt: nextDate }
    });

    const redemptions = await Redemption.countDocuments({
      createdAt: { $gte: targetDate, $lt: nextDate }
    });

    const students = await User.countDocuments({ role: 'STUDENT' });

    res.json({
      success: true,
      summary: {
        date: date,
        totalBookings: bookings,
        totalRedemptions: redemptions,
        totalStudents: students,
        bookingRate: students > 0 ? ((bookings / students) * 100).toFixed(2) : 0
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Daily detailed report
exports.getDailyReport = async (req, res) => {
  try {
    const { date } = req.query;
    const targetDate = new Date(date);
    targetDate.setHours(0, 0, 0, 0);

    const nextDate = new Date(targetDate);
    nextDate.setDate(nextDate.getDate() + 1);

    const bookings = await Booking.find({
      date: { $gte: targetDate, $lt: nextDate }
    })
      .populate('userId', 'userId email fullName')
      .lean();

    const redemptions = await Redemption.find({
      createdAt: { $gte: targetDate, $lt: nextDate }
    })
      .populate('userId', 'userId email fullName')
      .lean();

    res.json({
      success: true,
      report: {
        date,
        bookings,
        redemptions,
        summary: {
          totalBookings: bookings.length,
          totalRedemptions: redemptions.length
        }
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Student list report
exports.getStudentReport = async (req, res) => {
  try {
    const students = await User.find({ role: 'STUDENT' })
      .select('userId email fullName rollNumber department hostelRoomNumber createdAt')
      .lean();

    const studentStats = await Promise.all(
      students.map(async (student) => {
        const wallet = await Wallet.findOne({ userId: student._id });
        const bookings = await Booking.countDocuments({ userId: student._id });
        const redemptions = await Redemption.countDocuments({ userId: student._id });

        return {
          ...student,
          tokens: wallet ? wallet.totalTokens : 0,
          bookings,
          redemptions
        };
      })
    );

    res.json({ success: true, students: studentStats });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Redemption report
exports.getRedemptionReport = async (req, res) => {
  try {
    const redemptions = await Redemption.find()
      .populate('userId', 'userId email fullName')
      .sort({ createdAt: -1 })
      .lean();

    res.json({ success: true, redemptions });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Token allocation report
exports.getAllocationReport = async (req, res) => {
  try {
    const wallets = await Wallet.find()
      .populate('userId', 'userId email fullName')
      .lean();

    res.json({ success: true, allocations: wallets });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Monthly unused tokens report
exports.getMonthlyUnusedReport = async (req, res) => {
  try {
    const currentMonth = new Date();
    currentMonth.setDate(1);
    currentMonth.setHours(0, 0, 0, 0);

    const nextMonth = new Date(currentMonth);
    nextMonth.setMonth(nextMonth.getMonth() + 1);

    const wallets = await Wallet.find()
      .populate('userId', 'userId email fullName')
      .lean();

    const unusedTokens = wallets.map((wallet) => ({
      userId: wallet.userId,
      breakfastTokens: wallet.breakfastTokens,
      lunchTokens: wallet.lunchTokens,
      snacksTokens: wallet.snacksTokens,
      dinnerTokens: wallet.dinnerTokens,
      totalUnused: wallet.totalTokens
    }));

    res.json({
      success: true,
      month: currentMonth.toISOString().split('T')[0],
      unusedTokens
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Excel export helpers (return JSON, frontend can convert to Excel)
exports.getStudentReportExcel = async (req, res) => {
  try {
    const students = await User.find({ role: 'STUDENT' })
      .select('userId email fullName rollNumber department hostelRoomNumber')
      .lean();

    res.json({
      success: true,
      format: 'excel',
      data: students,
      filename: `students_${new Date().toISOString().split('T')[0]}.xlsx`
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getRedemptionReportExcel = async (req, res) => {
  try {
    const redemptions = await Redemption.find()
      .populate('userId', 'userId email fullName')
      .lean();

    res.json({
      success: true,
      format: 'excel',
      data: redemptions,
      filename: `redemptions_${new Date().toISOString().split('T')[0]}.xlsx`
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getAllocationReportExcel = async (req, res) => {
  try {
    const wallets = await Wallet.find()
      .populate('userId', 'userId email fullName')
      .lean();

    res.json({
      success: true,
      format: 'excel',
      data: wallets,
      filename: `allocations_${new Date().toISOString().split('T')[0]}.xlsx`
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getMonthlyUnusedReportExcel = async (req, res) => {
  try {
    const wallets = await Wallet.find()
      .populate('userId', 'userId email fullName')
      .lean();

    res.json({
      success: true,
      format: 'excel',
      data: wallets,
      filename: `unused_tokens_${new Date().toISOString().split('T')[0]}.xlsx`
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
