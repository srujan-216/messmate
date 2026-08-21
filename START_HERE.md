# 🚀 START HERE - Run MessMate

**Flutter is not installed on the current system, but everything else is ready!**

Follow these steps on your computer to run the app.

---

## ✅ Prerequisites (Do This First)

### 1. **Install Flutter**
   - Download: https://flutter.dev/docs/get-started/install
   - Choose your OS (Windows, Mac, Linux)
   - Follow installation steps
   - Add Flutter to PATH

### 2. **Verify Installation**
   
   Open Terminal/CMD and run:
   ```bash
   flutter --version
   dart --version
   ```
   
   Should see version numbers (e.g., `Flutter 3.13.0`)

---

## 🚀 Run the App (5 minutes)

### **Step 1: Navigate to Project**
```bash
cd D:\MessMate-main
```
(Or wherever you saved MessMate folder)

### **Step 2: Install Dependencies**
```bash
flutter pub get
```

**Expected Output:**
```
Running "flutter pub get" in MessMate...
Resolving dependencies...
+ http 1.2.1
+ provider 6.1.2
+ socket_io_client 3.1.6
... (more packages)
✓ Got dependencies
```

### **Step 3: Run on Chrome**
```bash
flutter run -d chrome
```

**Expected Output:**
```
Launching lib/main.dart on Chrome in debug mode...
Building for web...
✓ Built for web
Launching Chrome...
✓ Chrome already running
Launching URL: http://localhost:54321/
```

Chrome will open automatically with the app.

---

## 🧪 Test the App

### **1. Login Screen**
You should see:
- MessMate logo
- "Your meal tokens, without the paper." subtitle
- Email/ID field
- Password field
- Sign in button

### **2. Login with Test Credentials**

**Option A: Student**
```
Email: BT19CSE001
Password: password
```

**Option B: Admin**
```
Email: ADMIN001
Password: password
```

Click "Sign in"

### **3. After Login**

**Student will see Dashboard with:**
- ✅ Welcome greeting
- ✅ Wallet card (Breakfast, Lunch, Snacks, Dinner tokens)
- ✅ 6 action cards:
  - Redeem Meal
  - Menu
  - Profile
  - Meal History
  - Book Meals
  - My Tokens

**Admin will see Dashboard with:**
- ✅ Welcome greeting
- ✅ Today's Overview card
- ✅ Quick Actions:
  - Generate Meal QR
  - Daily Bookings
  - Token Management
  - Manage Students
  - Manage Menu
  - Reports

### **4. Test Each Feature**

**Test Booking (Student):**
1. Click "Book Meals" button
2. See tomorrow's date
3. See 4 meals (Breakfast, Lunch, Snacks, Dinner)
4. Check checkboxes to book meals
5. Click "Save Booking"
6. Should see "Booking saved" message

**Test Wallet (Student):**
1. Click "My Tokens" button
2. See token breakdown (Given, Booked, Eaten, Waiting, Missed)
3. Change date range
4. Should show different periods

**Test Admin Dashboard:**
1. Login as admin
2. See registered students count
3. See active session info
4. See redeemed count
5. Click "Generate Meal QR" to start session
6. See QR code for students to scan

---

## ⌨️ Keyboard Shortcuts (While Running)

```
r - Hot reload (reload code changes)
R - Hot restart (full restart)
w - Toggle widget inspector
t - Toggle elevation checker
d - Detach (app keeps running, flutter command exits)
q - Quit (close app)
s - Screenshot (saves to project folder)
```

---

## 🎯 Verify Everything Works

- [ ] App opens in Chrome
- [ ] Login screen visible
- [ ] Can login with test credentials
- [ ] Redirects to correct dashboard (student or admin)
- [ ] Dashboard loads with content
- [ ] Wallet balance shows
- [ ] Can click buttons without errors
- [ ] No red error messages
- [ ] No console errors (F12 → Console tab)

---

## 🐛 Troubleshooting

### "Flutter command not found"
```bash
# Add Flutter to PATH
# Windows: setx PATH "%PATH%;C:\path\to\flutter\bin"
# Mac/Linux: export PATH="$PATH:/path/to/flutter/bin"

# Restart terminal and try again
flutter --version
```

### "Chrome not found"
```bash
# Install Chrome from: https://www.google.com/chrome/
# Then run again: flutter run -d chrome
```

### "Port already in use (port 54321)"
```bash
flutter run -d chrome --web-port=8080
```
(Will use port 8080 instead)

### "Black screen / app not loading"
```bash
# Clean build
flutter clean
flutter pub get
flutter run -d chrome
```

### "Connection refused to backend"
- This is expected if backend isn't running
- App connects to production API automatically
- If you want local backend, see RUN_LOCALLY.md

### "Login fails"
- Check credentials (case-sensitive)
- Check Flutter logs: `flutter logs`
- Wait a moment and try again

---

## 📊 Expected Behavior

### When Everything Works
✅ App loads in Chrome in <3 seconds  
✅ Login screen appears immediately  
✅ Can authenticate with test credentials  
✅ Dashboard shows after login  
✅ All buttons are clickable  
✅ Data loads without errors  
✅ No red errors in console  

### What Connects Automatically
✅ Backend API (https://messmate-backend.onrender.com)  
✅ Socket.IO for real-time updates  
✅ Local storage for offline support  

---

## 🎊 You're Done!

Once app is running:

1. **Keep terminal open** (app keeps running)
2. **Test all features** (booking, wallet, redeem, etc.)
3. **Make changes** if needed (will hot-reload)
4. **When done**, press `q` to quit

---

## 📱 Run on Phone (Optional)

### Android:
```bash
flutter run
```
(Requires Android emulator or device with USB debugging)

### iOS (Mac only):
```bash
flutter run -d ios
```
(Requires iOS simulator or device)

---

## 🚀 Deploy When Ready

After verifying everything works locally:

```bash
git add -A
git commit -m "feat: local testing complete - app works"
git push origin main
```

GitHub Actions will automatically:
1. Build Flutter Web
2. Deploy to Vercel (frontend)
3. Deploy to Render (backend)
4. App goes live!

---

## 📞 Quick Reference

| Command | What it does |
|---------|------------|
| `flutter pub get` | Install packages |
| `flutter run -d chrome` | Run on Chrome |
| `flutter run` | Run on emulator/phone |
| `flutter clean` | Clean build files |
| `flutter logs` | View app logs |
| `flutter devices` | List devices |
| `flutter build web` | Build for production |

---

## 🎯 Next Steps

1. **Install Flutter** (if not already done)
2. **Run app**: `flutter run -d chrome`
3. **Test features** using credentials above
4. **Verify everything works** ✅
5. **Deploy**: `git push origin main`

---

**That's it! Your MessMate app is ready to run!** 🎉

Questions? Check the other documentation files:
- `QUICKSTART.md` - Ultra-fast setup
- `SETUP.md` - Detailed guide
- `README.md` - Full project overview
- `PROJECT_STATUS.md` - Current status

Good luck! 🚀
