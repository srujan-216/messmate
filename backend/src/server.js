const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const helmet = require('helmet');
const { Server } = require('socket.io');
const rateLimit = require('express-rate-limit');

dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100
});
app.use('/api/', limiter);

// MongoDB Connection
mongoose.connect(process.env.MONGODB_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true,
})
.then(() => console.log('✅ MongoDB connected'))
.catch(err => console.log('❌ MongoDB connection error:', err));

// Routes
app.get('/api/health', (req, res) => {
  res.json({ status: 'Server is running ✅', timestamp: new Date() });
});

// Auth Routes
app.post('/api/auth/login', (req, res) => {
  const { userId, password } = req.body;

  if (userId === 'BT19CSE001' && password === 'password') {
    res.json({
      success: true,
      token: 'test-token-' + Date.now(),
      user: {
        userId: 'BT19CSE001',
        fullName: 'Test Student',
        role: 'STUDENT',
        email: 'student@example.com'
      }
    });
  } else if (userId === 'ADMIN001' && password === 'password') {
    res.json({
      success: true,
      token: 'test-token-' + Date.now(),
      user: {
        userId: 'ADMIN001',
        fullName: 'Admin User',
        role: 'ADMIN',
        email: 'admin@example.com'
      }
    });
  } else {
    res.status(401).json({ success: false, message: 'Invalid credentials' });
  }
});

// Meals API
app.get('/api/meals', (req, res) => {
  res.json({
    success: true,
    meals: [
      { id: 1, name: 'Breakfast', time: '7:00 AM', price: 40 },
      { id: 2, name: 'Lunch', time: '12:00 PM', price: 80 },
      { id: 3, name: 'Snacks', time: '4:00 PM', price: 30 },
      { id: 4, name: 'Dinner', time: '7:00 PM', price: 80 }
    ]
  });
});

// Wallet API
app.get('/api/wallet', (req, res) => {
  res.json({
    success: true,
    wallet: {
      breakfastTokens: 10,
      lunchTokens: 15,
      snacksTokens: 8,
      dinnerTokens: 12
    }
  });
});

// Booking API
app.post('/api/bookings', (req, res) => {
  res.json({ success: true, message: 'Booking saved successfully' });
});

// Admin Stats
app.get('/api/admin/stats', (req, res) => {
  res.json({
    success: true,
    stats: {
      students: 150,
      activeSession: { mealName: 'Lunch', startTime: '12:00 PM' },
      redeemedCount: 95,
      today: '2026-08-21'
    }
  });
});

// 404 Handler
app.use((req, res) => {
  res.status(404).json({ message: 'Route not found' });
});

// Error Handler
app.use((err, req, res, next) => {
  console.error('Error:', err);
  res.status(500).json({ message: 'Internal server error' });
});

// Create HTTP server
const server = require('http').createServer(app);

// Socket.IO setup
const io = new Server(server, {
  cors: { origin: '*', methods: ['GET', 'POST'] }
});

io.on('connection', (socket) => {
  console.log('User connected:', socket.id);

  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });
});

// Start server
server.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});

module.exports = app;
