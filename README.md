# MessMate - Hostel Mess Management System

A complete hostel mess management solution with real-time meal booking, token wallet system, QR-based meal redemption, and admin dashboard.

## 🚀 Quick Start

### Prerequisites
- Flutter 3.0+ 
- Dart 3.0+
- Node.js 16+ (for backend)
- MongoDB (local or cloud)

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run Locally
```bash
# Web (Chrome)
flutter run -d chrome

# Mobile/Emulator
flutter run
```

### 3. Configure Environment (Optional)
Create `.env.development`:
```
API_URL=http://localhost:5000
SOCKET_URL=http://localhost:5000
```

The app will work without `.env` - it defaults to local backend.

---

## ✨ Features

### For Students
- **📱 Meal Booking** - Book tomorrow's meals with token management
- **🎫 Token Wallet** - Track breakfast, lunch, snacks, dinner tokens in real-time
- **🔐 QR Redemption** - Scan QR to redeem meals
- **📊 Token History** - View token usage by date range
- **📋 Meal Menu** - See daily meal offerings
- **🌐 Offline Mode** - Queue actions when offline, auto-sync when back online

### For Admins
- **📊 Dashboard** - Real-time stats (students, active sessions, redeemed count)
- **👥 Student Management** - Create and manage student accounts
- **🎫 Token Management** - Weekly allocation, late approvals, month-end returns
- **🍽️ Menu Management** - Publish daily menus
- **📋 Daily Bookings** - See meal preparation counts
- **🔄 Meal Sessions** - Generate QR codes for redemption
- **📈 Reports** - Students, meals, redemptions with Excel export

---

## 🏗️ Project Structure

```
MessMate/
├── lib/
│   ├── screens/           # 20+ UI screens
│   ├── services/          # API, Socket, Auth, Error handling
│   ├── providers/         # State management (Provider pattern)
│   ├── widgets/           # Reusable UI components
│   ├── models/            # Data models
│   ├── theme.dart         # Design system
│   └── main.dart          # App entry point
├── backend/               # Node.js backend APIs
├── web/                   # Flutter Web PWA files
├── pubspec.yaml           # Dependencies
└── README.md              # This file
```

---

## 🔧 Core Services

### API Service (`lib/services/api_service.dart`)
- 25+ REST endpoints
- JWT token management
- Automatic retry with exponential backoff
- Error handling with user-friendly messages

### Socket Service (`lib/services/socket_service.dart`)
- Real-time updates for meals, wallet, bookings
- Auto-reconnection logic
- Event streaming

### Auth Service (`lib/services/auth_service.dart`)
- Secure token storage with FlutterSecureStorage
- Login/logout
- Auto-login on app startup
- Token refresh

### Error Handler (`lib/services/error_handler.dart`)
- Centralized error messages
- SnackBar + Dialog helpers
- Status code mapping (401, 403, 429, 500)

### Offline Queue (`lib/services/offline_queue.dart`)
- Persistent action queue
- Auto-sync when reconnected
- Retry logic with max retries

### App Provider (`lib/providers/app_provider.dart`)
- Central state management
- Manages all services
- Connection state tracking

---

## 📱 Key Screens

### Student Screens
- `login_screen.dart` - Authentication
- `student_dashboard.dart` - Home with wallet card
- `book_meals_screen.dart` - Tomorrow's meal booking
- `my_tokens_screen.dart` - Token history by date range
- `redeem_meal_screen.dart` - Meal redemption
- `qr_scanner_screen.dart` - QR scanning
- `student_menu_screen.dart` - Daily menu view

### Admin Screens
- `admin_dashboard.dart` - Overview + Quick actions
- `create_student_screen.dart` - Add new students
- `view_students_screen.dart` - Manage accounts
- `manage_menu_screen.dart` - Publish menus
- `generate_meal_qr_screen.dart` - Start meal sessions
- `admin_tokens_screen.dart` - Token operations
- `reports_screen.dart` - Analytics & export

---

## 🚀 Deployment

### Frontend (Flutter Web → Vercel)
```bash
# Build
flutter build web

# Deploy (CI/CD auto-deploys on git push)
git push origin main
```

### Backend (Node.js → Render)
Backend automatically deploys via GitHub Actions when pushed to main.

---

## 📊 Tech Stack

**Frontend:**
- Flutter 3.0+ (Web, iOS, Android)
- Provider for state management
- Socket.IO for real-time updates
- JWT authentication
- Offline-first architecture

**Backend:**
- Node.js + Express
- MongoDB with transactions
- Socket.IO for real-time
- JWT authentication
- Rate limiting

**Infrastructure:**
- Docker containerization
- GitHub Actions CI/CD
- Render (backend hosting)
- Vercel (frontend hosting)

---

## 🔐 Authentication

```dart
// Login
final provider = Provider.of<AppProvider>(context, listen: false);
final user = await provider.login(email, password);

// Logout
await provider.logout();
```

---

## 📡 Real-time Updates

Socket.IO automatically pushes updates for:
- Wallet balance changes
- New meal bookings
- Redemption confirmations
- Admin statistics

---

## 🌐 Offline Support

Actions are automatically queued when offline and synced when back online:
```dart
// When offline, action is queued
// When back online, auto-synced
// User is notified of sync status
```

---

## 📋 Dependencies

Key packages:
- `provider: ^6.1.2` - State management
- `http: ^1.2.1` - REST API
- `socket_io_client: ^3.1.6` - Real-time
- `flutter_secure_storage: ^9.0.0` - Secure token storage
- `mobile_scanner: ^7.0.1` - QR scanning
- `qr_flutter: ^4.1.0` - QR generation
- `intl: ^0.20.3` - Internationalization

See `pubspec.yaml` for all dependencies.

---

## 🧪 Running Locally

### 1. Install Flutter Dependencies
```bash
flutter pub get
```

### 2. Start Backend (if running locally)
```bash
cd backend
npm install
npm run dev
```

Backend will run on `http://localhost:5000`

### 3. Run Flutter App
```bash
# Chrome (Web)
flutter run -d chrome

# iOS Simulator
flutter run -d ios

# Android Emulator
flutter run -d emulator-id
```

### 4. Test Features
- Login with test credentials
- Book meals
- Check wallet balance
- Redeem a meal
- Check admin dashboard
- Test offline mode

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| App won't connect | Check backend is running on `http://localhost:5000` |
| QR scanner fails | Enable camera permissions on device |
| Login fails | Verify credentials and backend database connection |
| Offline sync not working | Check internet connection and backend availability |

---

## 📚 Additional Documentation

- **Backend API** - See `backend/README.md`
- **Deployment** - See `.github/workflows/`
- **PWA Features** - See `web/` folder

---

## ✅ Production Status

**Complete & Ready for Production**

- ✅ All 20+ screens implemented
- ✅ All 25+ backend APIs working
- ✅ Real-time updates with Socket.IO
- ✅ Offline mode with auto-sync
- ✅ Secure JWT authentication
- ✅ PWA (installable web app)
- ✅ CI/CD configured
- ✅ Docker containerization
- ✅ Error handling & validation
- ✅ Rate limiting active

---

## 🎯 Getting Started Checklist

- [ ] Run `flutter pub get`
- [ ] Run `flutter run -d chrome`
- [ ] Test login with credentials
- [ ] Test meal booking
- [ ] Test wallet view
- [ ] Test meal redemption
- [ ] Test admin dashboard
- [ ] Deploy with `git push origin main`

---

**Version:** 1.0.0  
**Last Updated:** 2026-08-21  
**Status:** Production-Ready ✅
