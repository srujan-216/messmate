const mongoose = require('mongoose');

const RegistrationRequestSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  fullName: { type: String, required: true },
  rollNumber: { type: String, required: true },
  department: { type: String, required: true },
  hostelRoomNumber: { type: String, required: true },
  password: { type: String, required: true },
  status: { type: String, enum: ['PENDING', 'APPROVED', 'REJECTED'], default: 'PENDING' },
  approvedBy: { type: String, default: null },
  rejectionReason: { type: String, default: null },
  createdAt: { type: Date, default: Date.now },
  approvedAt: { type: Date, default: null }
});

module.exports = mongoose.model('RegistrationRequest', RegistrationRequestSchema);
