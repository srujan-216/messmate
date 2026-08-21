const express = require('express');
const router = express.Router();
const bookingController = require('../controllers/bookingController');
const { authMiddleware } = require('../middleware/auth');

router.get('/tomorrow', authMiddleware, bookingController.getTomorrow);
router.get('/', authMiddleware, bookingController.getBookings);
router.post('/', authMiddleware, bookingController.saveBooking);

module.exports = router;
