const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

router.get('/stats', authMiddleware, adminMiddleware, adminController.getStats);
router.get('/bookings/daily', authMiddleware, adminMiddleware, adminController.getDailyBookings);
router.get('/students', authMiddleware, adminMiddleware, adminController.getStudents);
router.post('/students', authMiddleware, adminMiddleware, adminController.createStudent);

module.exports = router;
