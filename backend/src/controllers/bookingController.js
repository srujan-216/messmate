const Booking = require('../models/Booking');
const Wallet = require('../models/Wallet');

exports.getBookings = async (req, res) => {
  try {
    const { date } = req.query;
    const bookings = await Booking.find({
      userId: req.userId,
      date: { $gte: new Date(date) }
    });
    res.json({ success: true, bookings });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.saveBooking = async (req, res) => {
  try {
    const { date, breakfast, lunch, snacks, dinner } = req.body;
    const wallet = await Wallet.findOne({ userId: req.userId });

    let tokensNeeded = 0;
    if (breakfast) tokensNeeded++;
    if (lunch) tokensNeeded++;
    if (snacks) tokensNeeded++;
    if (dinner) tokensNeeded++;

    if (wallet.breakfastTokens < (breakfast ? 1 : 0) ||
        wallet.lunchTokens < (lunch ? 1 : 0) ||
        wallet.snacksTokens < (snacks ? 1 : 0) ||
        wallet.dinnerTokens < (dinner ? 1 : 0)) {
      return res.status(400).json({
        success: false,
        message: 'Insufficient tokens'
      });
    }

    let booking = await Booking.findOne({ userId: req.userId, date });
    if (!booking) {
      booking = new Booking({ userId: req.userId, date });
    }

    booking.breakfast = breakfast;
    booking.lunch = lunch;
    booking.snacks = snacks;
    booking.dinner = dinner;

    await booking.save();

    if (breakfast) wallet.breakfastTokens--;
    if (lunch) wallet.lunchTokens--;
    if (snacks) wallet.snacksTokens--;
    if (dinner) wallet.dinnerTokens--;

    await wallet.save();

    res.json({ success: true, booking, wallet });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
