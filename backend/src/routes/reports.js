const express = require('express');
const router = express.Router();
const reportController = require('../controllers/reportController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

// All reports require admin authentication
router.use(authMiddleware, adminMiddleware);

// Summary reports
router.get('/daily-summary', reportController.getDailySummary);
router.get('/daily', reportController.getDailyReport);

// Student reports
router.get('/students', reportController.getStudentReport);
router.get('/students/excel', reportController.getStudentReportExcel);

// Redemption reports
router.get('/redemptions', reportController.getRedemptionReport);
router.get('/redemptions/excel', reportController.getRedemptionReportExcel);

// Token allocation reports
router.get('/allocations', reportController.getAllocationReport);
router.get('/allocations/excel', reportController.getAllocationReportExcel);

// Monthly unused tokens
router.get('/monthly-unused', reportController.getMonthlyUnusedReport);
router.get('/monthly-unused/excel', reportController.getMonthlyUnusedReportExcel);

module.exports = router;
