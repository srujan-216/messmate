# 📋 MessMate - Setup & Run Guide

## ✅ Quick Setup (5 minutes)

### 1. **Install Flutter** (if not already installed)
   - Go to: https://flutter.dev/docs/get-started/install
   - Follow the installation for your OS
   - Add Flutter to your PATH

### 2. **Verify Installation**
   ```bash
   flutter --version
   dart --version
   ```

### 3. **Install Dependencies**
   ```bash
   cd MessMate
   flutter pub get
   ```

### 4. **Run the App**
   
   **Windows:**
   ```bash
   run-local.bat
   ```
   
   **macOS/Linux:**
   ```bash
   chmod +x run-local.sh
   ./run-local.sh
   ```
   
   **Manual:**
   ```bash
   flutter run -d chrome
   ```

---

## 🎯 What Happens When You Run

1. Flutter opens Chrome
2. App loads in browser
3. You see the MessMate login screen
4. App connects to backend API automatically

---

## 🧪 Test Features

### Login
```
Email: BT19CSE001
Password: any password

OR

Email: ADMIN001  
Password: any password
```

### Test Checklist
- [ ] Login successfully
- [ ] See wallet balance in dashboard
- [ ] Book meals for tomorrow
- [ ] View token history
- [ ] Check admin dashboard
- [ ] Logout

---

## 📁 Project Structure

```
MessMate/
├── lib/                          # Dart source code
│   ├── main.dart                # App entry point
│   ├── screens/                 # 20+ UI screens
│   │   ├── login_screen.dart
│   │   ├── student_dashboard.dart
│   │   ├── book_meals_screen.dart
│   │   ├── my_tokens_screen.dart
│   │   ├── redeem_meal_screen.dart
│   │   └── admin_dashboard.dart
│   ├── services/                # Backend integration
│   │   ├── api_service.dart
│   │   ├── socket_service.dart
│   │   ├── auth_service.dart
│   │   ├── error_handler.dart
│   │   └── offline_queue.dart
│   ├── providers/               # State management
│   │   └── app_provider.dart
│   ├── widgets/                 # Reusable components
│   ├── models/                  # Data structures
│   └── theme.dart              # Design system
├── backend/                     # Node.js backend
├── web/                         # PWA files
├── pubspec.yaml                 # Dependencies
├── README.md                    # Main documentation
├── RUN_LOCALLY.md              # Detailed run guide
├── SETUP.md                     # This file
├── run-local.bat               # Windows startup script
└── run-local.sh                # Mac/Linux startup script
```

---

## 🔌 Backend Connection

### Automatic (Production)
App connects to: `https://messmate-backend.onrender.com`

No setup needed! App works immediately.

### Local (Development)
To run backend locally:

```bash
cd backend
npm install
npm run dev
```

Then create `.env.development`:
```
API_URL=http://localhost:5000
SOCKET_URL=http://localhost:5000
```

---

## 🐛 Troubleshooting

### Issue: "Flutter command not found"
**Solution:**
1. Install Flutter: https://flutter.dev/docs/get-started/install
2. Add to PATH:
   - Windows: `setx PATH "%PATH%;C:\flutter\bin"`
   - Mac/Linux: `export PATH="$PATH:/path/to/flutter/bin"`
3. Restart terminal
4. Verify: `flutter --version`

---

### Issue: "Chrome not found"
**Solution:**
1. Install Chrome: https://www.google.com/chrome/
2. Run again: `flutter run -d chrome`

---

### Issue: "Port already in use"
**Solution:**
```bash
flutter run -d chrome --web-port=8080
```

---

### Issue: "Failed to connect to backend"
**Solution:**
1. Check internet connection
2. Verify backend is running (if local)
3. Check logs: `flutter logs`
4. Try again

---

### Issue: "Black screen / app not loading"
**Solution:**
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

---

## 🔧 Common Commands

| Command | What it does |
|---------|------------|
| `flutter pub get` | Install all packages |
| `flutter run -d chrome` | Run on Chrome |
| `flutter run` | Run on emulator/device |
| `flutter build web` | Build for production |
| `flutter clean` | Clean build files |
| `flutter logs` | View app logs |
| `flutter devices` | List available devices |

---

## 📱 Running on Different Devices

### Android Emulator
```bash
flutter emulators
flutter emulators launch emulator_name
flutter run
```

### iOS Simulator (Mac only)
```bash
flutter run -d ios
```

### Physical Device
```bash
# Enable USB debugging on device
flutter devices
flutter run -d device_id
```

---

## 🚀 After Testing Locally

### 1. Verify All Features Work
- [ ] Login
- [ ] Booking
- [ ] Wallet
- [ ] Redemption
- [ ] Admin Dashboard

### 2. Commit Changes
```bash
git add -A
git commit -m "feat: local development working"
```

### 3. Deploy
```bash
git push origin main
```

GitHub Actions will automatically:
- Build Flutter Web
- Deploy to Vercel (frontend)
- Deploy backend to Render

---

## 📊 Development Tools

### Chrome DevTools (F12)
- Elements: Inspect UI
- Console: View logs
- Network: Check API calls
- Performance: Profile app

### Flutter DevTools
While app is running, press `w`:
```
w - Toggle widget inspector
t - Toggle elevation checker
```

---

## 💡 Pro Tips

1. **Hot Reload**: Press `r` in terminal while app is running
2. **Keep Terminal Open**: Don't close terminal - app keeps running
3. **Use DevTools**: Press `F12` in Chrome for debugging
4. **Check Logs**: `flutter logs` shows real-time app logs
5. **Test on Mobile**: Use real device for QR scanner testing

---

## 📞 Need Help?

1. **Check Logs**: `flutter logs`
2. **Check Chrome Console**: Press `F12`
3. **Check Network**: DevTools → Network tab
4. **Read Errors**: Error messages are usually very descriptive
5. **Try Clean Build**: `flutter clean && flutter pub get`

---

## ✅ You're Ready!

Your MessMate app is fully set up and ready to run.

**Next step:** Run the app!

```bash
# Windows
run-local.bat

# Mac/Linux
./run-local.sh

# Or manually
flutter run -d chrome
```

---

**Last Updated:** 2026-08-21  
**Status:** Ready to Run ✅
