const User = require('../models/User');
const Booking = require('../models/Booking');
const Redemption = require('../models/Redemption');
const Wallet = require('../models/Wallet');

exports.getStats = async (req, res) => {
  try {
    const students = await User.countDocuments({ role: 'STUDENT' });
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const redeemedCount = await Redemption.countDocuments({
      redemptionTime: { $gte: today }
    });

    res.json({
      success: true,
      stats: {
        students,
        redeemedCount,
        activeSession: { mealName: 'Lunch', startTime: '12:00 PM' },
        today: today.toISOString().split('T')[0]
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getDailyBookings = async (req, res) => {
  try {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const bookings = await Booking.find({
      date: { $gte: today }
    });

    const summary = {
      breakfast: bookings.filter(b => b.breakfast).length,
      lunch: bookings.filter(b => b.lunch).length,
      snacks: bookings.filter(b => b.snacks).length,
      dinner: bookings.filter(b => b.dinner).length
    };

    res.json({ success: true, bookings: summary });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getStudents = async (req, res) => {
  try {
    const students = await User.find({ role: 'STUDENT' });
    res.json({ success: true, students });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.createStudent = async (req, res) => {
  try {
    const { userId, email, password, fullName } = req.body;

    const student = new User({
      userId,
      email,
      password,
      fullName,
      role: 'STUDENT'
    });

    await student.save();
    await Wallet.create({ userId: student._id });

    res.status(201).json({ success: true, student });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
