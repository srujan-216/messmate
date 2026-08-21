const mongoose = require('mongoose');
const User = require('../models/User');
const Wallet = require('../models/Wallet');

const seedTestUsers = async () => {
  try {
    // Check if test users already exist
    const studentExists = await User.findOne({ userId: 'BT19CSE001' });
    const adminExists = await User.findOne({ userId: 'ADMIN001' });

    if (studentExists && adminExists) {
      console.log('✅ Test users already exist');
      return;
    }

    // Create test student
    if (!studentExists) {
      const student = new User({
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
      console.log('✅ Test student created: BT19CSE001');

      // Create wallet for student
      await Wallet.create({
        userId: student._id,
        breakfastTokens: 10,
        lunchTokens: 15,
        snacksTokens: 8,
        dinnerTokens: 12
      });
      console.log('✅ Wallet created for student');
    }

    // Create test admin
    if (!adminExists) {
      const admin = new User({
        userId: 'ADMIN001',
        email: 'admin@messmate.com',
        password: 'password',
        fullName: 'Admin User',
        role: 'ADMIN'
      });

      await admin.save();
      console.log('✅ Test admin created: ADMIN001');
    }

  } catch (err) {
    console.error('❌ Seed error:', err.message);
  }
};

module.exports = seedTestUsers;
