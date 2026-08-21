const express = require('express');
const router = express.Router();
const registrationController = require('../controllers/registrationController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

// Student registration
router.post('/register', registrationController.registerStudent);

// Admin endpoints
router.get('/pending', authMiddleware, adminMiddleware, registrationController.getPendingRegistrations);
router.post('/:registrationId/approve', authMiddleware, adminMiddleware, registrationController.approveRegistration);
router.post('/:registrationId/reject', authMiddleware, adminMiddleware, registrationController.rejectRegistration);

module.exports = router;
