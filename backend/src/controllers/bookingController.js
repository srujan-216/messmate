const Booking = require('../models/Booking');
const Wallet = require('../models/Wallet');

// Booking cutoff time: 22:30 IST (10:30 PM)
const BOOKING_CUTOFF_HOUR = 22;
const BOOKING_CUTOFF_MINUTE = 30;

exports.getTomorrow = async (req, res) => {
  try {
    // Get tomorrow's date
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    tomorrow.setHours(0, 0, 0, 0);

    const bookingDateStr = tomorrow.toLocaleDateString('en-IN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit'
    }).split('/').reverse().join('-');

    // Check if booking is still open (before 22:30 IST)
    const now = new Date();
    const istTime = new Date(now.toLocaleString('en-US', { timeZone: 'Asia/Kolkata' }));

    const bookingOpen = !(
      istTime.getHours() > BOOKING_CUTOFF_HOUR ||
      (istTime.getHours() === BOOKING_CUTOFF_HOUR && istTime.getMinutes() >= BOOKING_CUTOFF_MINUTE)
    );

    // Get existing booking for tomorrow
    const booking = await Booking.findOne({
      userId: req.userId,
      date: tomorrow
    });

    // Get wallet
    const wallet = await Wallet.findOne({ userId: req.userId });

    res.json({
      success: true,
      bookingDate: tomorrow.toLocaleDateString('en-IN', {
        weekday: 'short',
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
      }),
      bookingOpen,
      cutoff: '22:30 IST',
      booking: booking ? {
        breakfast: booking.breakfast,
        lunch: booking.lunch,
        snacks: booking.snacks,
        dinner: booking.dinner
      } : null,
      wallet: wallet ? {
        breakfastTokens: wallet.breakfastTokens,
        lunchTokens: wallet.lunchTokens,
        snacksTokens: wallet.snacksTokens,
        dinnerTokens: wallet.dinnerTokens
      } : { breakfastTokens: 0, lunchTokens: 0, snacksTokens: 0, dinnerTokens: 0 }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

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
    let wallet = await Wallet.findOne({ userId: req.userId });

    // Create wallet if it doesn't exist
    if (!wallet) {
      wallet = new Wallet({
        userId: req.userId,
        breakfastTokens: 0,
        lunchTokens: 0,
        snacksTokens: 0,
        dinnerTokens: 0
      });
      await wallet.save();
    }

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
