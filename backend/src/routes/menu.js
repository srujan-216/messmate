const express = require('express');
const router = express.Router();
const menuController = require('../controllers/menuController');
const { authMiddleware, adminMiddleware } = require('../middleware/auth');

// Get menu for specific date
router.get('/:date', authMiddleware, menuController.getMenu);

// Save menu (admin only)
router.post('/', authMiddleware, adminMiddleware, menuController.saveMenu);

// Reset menu to template (admin only)
router.delete('/:date', authMiddleware, adminMiddleware, menuController.resetMenu);

// Get template
router.get('/template/get', authMiddleware, menuController.getTemplate);

// Update template (admin only)
router.put('/template/update', authMiddleware, adminMiddleware, menuController.updateTemplate);

module.exports = router;
