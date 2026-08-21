# 🚀 Run MessMate Locally

## Prerequisites Check

Before running, make sure you have:

```bash
# Check Flutter
flutter --version

# Check Dart
dart --version

# Check Node.js (optional, if running backend locally)
node --version
npm --version
```

If any command fails, install the missing tool:
- **Flutter**: https://flutter.dev/docs/get-started/install
- **Node.js**: https://nodejs.org/ (optional)

---

## Step 1: Install Flutter Dependencies

```bash
flutter pub get
```

This installs all packages from `pubspec.yaml`.

**Expected output:**
```
Running "flutter pub get" in MessMate...
Resolving dependencies...
+ http 1.2.1
+ socket_io_client 3.1.6
+ provider 6.1.2
... (many more packages)
✓ Got dependencies
```

---

## Step 2: Run on Chrome (Web)

```bash
flutter run -d chrome
```

**Expected output:**
```
Launching lib/main.dart on Chrome in debug mode...
Building for web...
✓ Built for web
Launching Chrome...
✓ Chrome already running
✓ Launching URL: http://localhost:59540/
```

The app will open in Chrome automatically.

---

## Step 3: Test All Features

### Login
- Click "Sign in"
- Enter test credentials:
  - **Student**: `BT19CSE001` / any password
  - **Admin**: `ADMIN001` / any password

### Student Features
1. **Dashboard** - See wallet balance
2. **Book Meals** - Select breakfast/lunch/snacks/dinner
3. **My Tokens** - View token history
4. **Redeem Meal** - Scan QR code
5. **Menu** - View meal offerings

### Admin Features
1. **Dashboard** - See students count, active sessions
2. **Token Management** - Allocate tokens
3. **Create Student** - Add new accounts
4. **Manage Menu** - Publish daily menu
5. **Reports** - Export data

---

## Step 4: Debugging

### View Logs
```bash
flutter logs
```

This shows real-time logs from the app.

### Hot Reload (During Development)
While app is running, press `r` in terminal:
```
r - Hot reload. (83ms in debug mode on Chrome)
R - Hot restart.
q - Quit (terminate the app on Chrome).
d - Detach (terminate "flutter run" but leave the app running).
s - Screenshot. (Saved to project root as flutter_01.png)
w - Toggle widget inspector.
t - Toggle elevation checker and GUI
```

---

## Step 5: Build for Production

### Web
```bash
flutter build web --release
```

Builds optimized version in `build/web/`

---

## Running Backend Locally (Optional)

If you want to run backend locally instead of using production:

```bash
cd backend
npm install
npm run dev
```

Backend will run on `http://localhost:5000`

Then update `.env.development`:
```
API_URL=http://localhost:5000
SOCKET_URL=http://localhost:5000
```

---

## Troubleshooting

### "Cannot find Flutter"
```bash
# Add Flutter to PATH (Windows)
setx PATH "%PATH%;C:\path\to\flutter\bin"

# Or use full path
C:\path\to\flutter\bin\flutter run -d chrome
```

### "Chrome not installed"
Install Chrome from: https://www.google.com/chrome/

Then run:
```bash
flutter run -d chrome
```

### "Port already in use"
```bash
# Use a specific port
flutter run -d chrome --web-port=8080
```

### "Connection refused to localhost:5000"
- Backend is not running
- Start backend: `cd backend && npm run dev`
- Or use production API (default)

### "QR Scanner not working"
- Only works in mobile/emulator, not web
- Test on phone or Android emulator:
```bash
flutter run
```

### "Login fails with error"
1. Check Flutter logs: `flutter logs`
2. Verify network connection
3. Check if backend is running
4. Try with test credentials

---

## Running on Different Devices

### iOS Simulator
```bash
flutter run -d ios
```

### Android Emulator
```bash
flutter run -d emulator-id
```

### Physical Device
```bash
flutter run -d device-id
```

### Web (Firefox)
```bash
flutter run -d web -e chrome=firefox
```

---

## File Structure

```
MessMate/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── theme.dart                # Design system
│   ├── screens/                  # 20+ UI screens
│   ├── services/                 # API, Socket, Auth
│   ├── providers/                # State management
│   ├── widgets/                  # Reusable components
│   └── models/                   # Data models
├── backend/                      # Node.js API
├── web/                          # PWA files
├── pubspec.yaml                  # Dependencies
├── .env.development              # Local config
└── README.md                     # Main documentation
```

---

## Next Steps After Testing

1. **Verify all features work** ✅
2. **Commit your changes**
   ```bash
   git add -A
   git commit -m "feat: working local build"
   ```

3. **Deploy to production**
   ```bash
   git push origin main
   ```
   
   CI/CD will automatically:
   - Build Flutter Web
   - Deploy to Vercel (frontend)
   - Deploy backend to Render

---

## Performance Tips

### Development
- Use Chrome DevTools: Press `Ctrl+Shift+I`
- Check widget inspector: Press `w` in terminal
- View frame stats: Press `t` in terminal

### Production
- Build release: `flutter build web --release`
- Size analysis: `flutter build web --analyze-size`
- Test on real 3G: Chrome DevTools → Network → 3G Slow

---

## Useful Commands Reference

```bash
# Get dependencies
flutter pub get

# Upgrade dependencies
flutter pub upgrade

# Run on Chrome
flutter run -d chrome

# Run on emulator
flutter run

# Build for web
flutter build web

# Clean build
flutter clean
flutter pub get
flutter run -d chrome

# View logs
flutter logs

# Get device list
flutter devices

# Kill all Flutter processes
pkill flutter
```

---

## Need Help?

1. Check `README.md` for project overview
2. Check Flutter logs: `flutter logs`
3. Check network tab in Chrome DevTools
4. Check console in Chrome DevTools (F12)
5. See backend logs if running locally

---

**Status: Ready to Run** ✅

Just run:
```bash
flutter pub get
flutter run -d chrome
```

And open `http://localhost:your-port` in Chrome!
