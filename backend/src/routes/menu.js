const express = require('express');
const router = express.Router();
const menuController = require('../controllers/menuController');
const { authenticate, authorize } = require('../middleware/auth');

// Get menu for specific date
router.get('/:date', authenticate, menuController.getMenu);

// Save menu (admin only)
router.post('/', authenticate, authorize('ADMIN'), menuController.saveMenu);

// Reset menu to template (admin only)
router.delete('/:date', authenticate, authorize('ADMIN'), menuController.resetMenu);

// Get template
router.get('/template/get', authenticate, menuController.getTemplate);

// Update template (admin only)
router.put('/template/update', authenticate, authorize('ADMIN'), menuController.updateTemplate);

module.exports = router;
