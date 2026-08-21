const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

router.get('/stats', authMiddleware, adminMiddleware, adminController.getStats);
router.get('/bookings/daily', authMiddleware, adminMiddleware, adminController.getDailyBookings);
router.get('/students', authMiddleware, adminMiddleware, adminController.getStudents);
router.post('/students', authMiddleware, adminMiddleware, adminController.createStudent);
router.patch('/students/:userId/status', authMiddleware, adminMiddleware, adminController.updateStudentStatus);
router.put('/students/:userId/reset-password', authMiddleware, adminMiddleware, adminController.resetStudentPassword);

module.exports = router;
