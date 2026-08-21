const RegistrationRequest = require('../models/RegistrationRequest');
const User = require('../models/User');
const Wallet = require('../models/Wallet');
const bcrypt = require('bcryptjs');

// Student requests registration
exports.registerStudent = async (req, res) => {
  try {
    const { email, fullName, rollNumber, department, hostelRoomNumber, password, confirmPassword } = req.body;

    // Validation
    if (!email || !fullName || !rollNumber || !department || !hostelRoomNumber || !password) {
      return res.status(400).json({ success: false, message: 'All fields are required' });
    }

    if (password !== confirmPassword) {
      return res.status(400).json({ success: false, message: 'Passwords do not match' });
    }

    // Check if already registered or exists
    const existingRequest = await RegistrationRequest.findOne({ email });
    if (existingRequest && existingRequest.status === 'PENDING') {
      return res.status(400).json({ success: false, message: 'Registration already pending approval' });
    }

    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(400).json({ success: false, message: 'Email already registered' });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create registration request
    const request = new RegistrationRequest({
      email,
      fullName,
      rollNumber,
      department,
      hostelRoomNumber,
      password: hashedPassword,
      status: 'PENDING'
    });

    await request.save();

    res.json({
      success: true,
      message: 'Registration request submitted. Please wait for admin approval.'
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Admin gets pending registrations
exports.getPendingRegistrations = async (req, res) => {
  try {
    const pending = await RegistrationRequest.find({ status: 'PENDING' });
    res.json({ success: true, registrations: pending });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Admin approves registration
exports.approveRegistration = async (req, res) => {
  try {
    const { registrationId } = req.params;
    const adminId = req.userId;

    const request = await RegistrationRequest.findById(registrationId);
    if (!request) {
      return res.status(404).json({ success: false, message: 'Registration request not found' });
    }

    if (request.status !== 'PENDING') {
      return res.status(400).json({ success: false, message: 'Registration already processed' });
    }

    // Create user account
    const user = new User({
      userId: request.rollNumber,
      email: request.email,
      fullName: request.fullName,
      password: request.password, // Already hashed
      role: 'STUDENT',
      rollNumber: request.rollNumber,
      department: request.department,
      hostelRoomNumber: request.hostelRoomNumber,
      isActive: true,
      mustChangePassword: false
    });

    await user.save();

    // Create wallet for student
    const wallet = new Wallet({
      userId: user._id,
      breakfastTokens: 0,
      lunchTokens: 0,
      snacksTokens: 0,
      dinnerTokens: 0
    });

    await wallet.save();

    // Update registration request
    request.status = 'APPROVED';
    request.approvedBy = adminId;
    request.approvedAt = new Date();
    await request.save();

    res.json({
      success: true,
      message: 'Registration approved. User account created.',
      user: {
        userId: user.userId,
        email: user.email,
        fullName: user.fullName
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Admin rejects registration
exports.rejectRegistration = async (req, res) => {
  try {
    const { registrationId } = req.params;
    const { reason } = req.body;

    const request = await RegistrationRequest.findById(registrationId);
    if (!request) {
      return res.status(404).json({ success: false, message: 'Registration request not found' });
    }

    if (request.status !== 'PENDING') {
      return res.status(400).json({ success: false, message: 'Registration already processed' });
    }

    request.status = 'REJECTED';
    request.rejectionReason = reason || 'No reason provided';
    await request.save();

    res.json({
      success: true,
      message: 'Registration request rejected.'
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
