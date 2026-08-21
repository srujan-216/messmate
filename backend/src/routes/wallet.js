const express = require('express');
const router = express.Router();
const walletController = require('../controllers/walletController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

router.get('/', authMiddleware, walletController.getWallet);
router.post('/allocate', authMiddleware, adminMiddleware, walletController.allocateTokens);

module.exports = router;
