const express = require('express');
const router = express.Router();
const mealSessionController = require('../controllers/mealSessionController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

// Student endpoints
router.get('/current', authMiddleware, mealSessionController.getCurrentMealSession);
router.get('/history', authMiddleware, mealSessionController.getMealHistory);
router.get('/session/:sessionId', authMiddleware, mealSessionController.getMealSession);
router.get('/qr/:qrCode', authMiddleware, mealSessionController.getMealSessionByQR);

// Admin endpoints
router.post('/start-session', authMiddleware, adminMiddleware, mealSessionController.startMealSession);
router.post('/end-session/:sessionId', authMiddleware, adminMiddleware, mealSessionController.endMealSession);
router.get('/admin/all', authMiddleware, adminMiddleware, mealSessionController.getAllMealSessions);
router.get('/admin/report/:sessionId', authMiddleware, adminMiddleware, mealSessionController.getMealSessionReport);

module.exports = router;
