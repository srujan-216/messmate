const express = require('express');
const router = express.Router();
const redemptionController = require('../controllers/redemptionController');
const { authMiddleware } = require('../middleware/auth');

router.post('/', authMiddleware, redemptionController.redeemMeal);
router.get('/', authMiddleware, redemptionController.getRedemptions);

module.exports = router;
