const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { authMiddleware } = require('../middleware/auth');
const User = require('../models/User');
const Wallet = require('../models/Wallet');

router.post('/login', authController.login);
router.post('/logout', authController.logout);
router.post('/register', authController.register);
router.put('/change-password', authMiddleware, authController.changePassword);

// Debug endpoint - create test student
router.post('/create-test-student', async (req, res) => {
  try {
    let student = await User.findOne({ userId: 'BT19CSE001' });
    if (!student) {
      student = new User({
        userId: 'BT19CSE001',
        email: 'student@messmate.com',
        password: 'password',
        fullName: 'Test Student',
        role: 'STUDENT',
        rollNumber: 'BT19CSE001',
        department: 'Computer Science',
        hostelRoomNumber: '101'
      });
      await student.save();

      await Wallet.create({
        userId: student._id,
        breakfastTokens: 10,
        lunchTokens: 15,
        snacksTokens: 8,
        dinnerTokens: 12
      });

      res.json({ success: true, message: 'Test student created', userId: 'BT19CSE001', email: 'student@messmate.com', password: 'password' });
    } else {
      res.json({ success: true, message: 'Student already exists', userId: 'BT19CSE001', email: 'student@messmate.com', password: 'password' });
    }
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// Debug endpoint - create test admin
router.post('/create-test-admin', async (req, res) => {
  try {
    let admin = await User.findOne({ userId: 'ADMIN001' });
    if (!admin) {
      admin = new User({
        userId: 'ADMIN001',
        email: 'admin@messmate.com',
        password: 'password',
        fullName: 'Admin User',
        role: 'ADMIN'
      });
      await admin.save();
      res.json({ success: true, message: 'Test admin created', userId: 'ADMIN001', email: 'admin@messmate.com', password: 'password' });
    } else {
      res.json({ success: true, message: 'Admin already exists', userId: 'ADMIN001', email: 'admin@messmate.com', password: 'password' });
    }
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

module.exports = router;
