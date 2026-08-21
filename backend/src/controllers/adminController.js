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
    const { userId, email, password, fullName, rollNumber, department, hostelRoomNumber, phone } = req.body;

    const existingUser = await User.findOne({ $or: [{ userId }, { email }] });
    if (existingUser) {
      return res.status(400).json({ success: false, message: 'Student already exists' });
    }

    const student = new User({
      userId,
      email,
      password,
      fullName,
      rollNumber,
      department,
      hostelRoomNumber,
      phone,
      role: 'STUDENT'
    });

    await student.save();
    await Wallet.create({ userId: student._id });

    res.status(201).json({ success: true, message: 'Student created', student });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.updateStudentStatus = async (req, res) => {
  try {
    const { userId } = req.params;
    const { active } = req.body;

    const student = await User.findById(userId);
    if (!student) {
      return res.status(404).json({ success: false, message: 'Student not found' });
    }

    student.active = active !== undefined ? active : !student.active;
    await student.save();

    res.json({ success: true, message: 'Student status updated', student });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.resetStudentPassword = async (req, res) => {
  try {
    const { userId } = req.params;
    const { newPassword } = req.body;

    if (!newPassword || newPassword.length < 6) {
      return res.status(400).json({ success: false, message: 'Password must be at least 6 characters' });
    }

    const student = await User.findById(userId);
    if (!student) {
      return res.status(404).json({ success: false, message: 'Student not found' });
    }

    student.password = newPassword;
    student.mustChangePassword = true;
    await student.save();

    res.json({ success: true, message: 'Password reset successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
