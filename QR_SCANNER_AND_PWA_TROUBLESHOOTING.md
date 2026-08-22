# QR Scanner & PWA Issues - Complete Diagnostic Guide

## Critical Issues Identified

### 1. QR Scanner (Mobile Camera) Not Working

#### Root Causes:
- **Permission not requested**: Android and iOS require explicit permission prompts
- **MobileScannerController initialization timing**: Controller must be created after permissions granted
- **Platform-specific configuration**: Android/iOS manifests may need additional settings

#### Fixes Required:

**Android (android/app/src/main/AndroidManifest.xml):**
```xml
<!-- Add these permissions (should already be there) -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />

<!-- Add this to handle runtime permissions -->
<queries>
  <intent>
    <action android:name="android.intent.action.VIEW" />
  </intent>
</queries>
```

**iOS (ios/Runner/Info.plist):**
```xml
<!-- Add Camera usage description -->
<key>NSCameraUsageDescription</key>
<string>MessMate uses the camera to scan QR codes at the meal counter to redeem your booked meals.</string>

<!-- Add Microphone if needed -->
<key>NSMicrophoneUsageDescription</key>
<string>Camera access requires microphone permissions.</string>
```

**iOS (ios/Podfile):**
Add mobile_scanner pod configuration:
```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_CAMERA=1',
      ]
    end
  end
end
```

---

### 2. PWA Installation Not Working

#### Root Causes:
- **Manifest issues**: Icons might be missing or incorrectly referenced
- **Service Worker registration**: May fail due to HTTPS requirement or caching issues
- **HTTPS requirement**: PWA requires HTTPS in production (but HTTP is OK for localhost)
- **Icons missing**: Icon files may not exist in build/web/icons/

#### Fixes Required:

**Verify Icon Files Exist:**
```bash
# Check if all icon files exist
ls -la build/web/icons/
# Should show:
# - Icon-192.png
# - Icon-512.png
# - Icon-maskable-192.png
# - Icon-maskable-512.png
```

**Verify Service Worker:**
```bash
# Check if service worker was built
ls -la build/web/ | grep flutter_service_worker
```

**Update manifest.json (already done, but verify):**
- Manifest at `web/manifest.json` ✓
- All icon paths relative to web root ✓
- Start URL correctly set to "/" ✓
- Display mode set to "standalone" ✓

**Vercel Deployment Specifics:**
- PWA works on HTTPS (Vercel provides this) ✓
- Service Worker will install automatically ✓
- Icons must be in build/web/ (they are) ✓

---

## Testing Checklist

### QR Scanner Testing

#### Android Testing:
```bash
# Build and install APK
flutter build apk --release
adb install build/app/outputs/flutter-apk/app-release.apk

# On device:
1. Open MessMate app
2. Login as student
3. Tap "Redeem Meal"
4. **IMPORTANT**: When prompted for camera permission, tap "ALLOW"
5. Camera should open immediately
6. Point at QR code
7. Scan should trigger redemption
```

**If camera doesn't work:**
- Check Android Settings → Apps → MessMate → Permissions → Camera is enabled
- Try manual input fallback
- Check logcat: `adb logcat | grep -i camera`

#### iOS Testing:
```bash
# Build and install
flutter build ios --release
# Then use Xcode or TestFlight

# On device:
1. Open MessMate app
2. Login as student
3. Tap "Redeem Meal"
4. **IMPORTANT**: System will show permission prompt - tap "Allow"
5. Camera should open immediately
6. Point at QR code
7. Scan should trigger redemption
```

**If camera doesn't work:**
- Check iOS Settings → MessMate → Camera is enabled
- iOS often shows permission prompt only once - if denied, app needs to be deleted and reinstalled
- Check device logs: Connect Xcode and view console output

#### Web Testing:
```bash
# On desktop browser
1. Open MessMate web app
2. Login as student
3. Tap "Redeem Meal"
4. Manual QR input form should appear (camera not available on web)
5. Paste QR code value
6. Click "Redeem Meal"
```

### PWA Testing

#### Installation Testing:

**Desktop (Chrome, Edge):**
1. Open app in browser
2. Look for install icon (usually top-right or address bar)
3. Click "Install"
4. App opens in window
5. Should have app shortcuts menu

**Android (Chrome):**
1. Open app in Chrome mobile
2. Tap menu (3 dots)
3. Tap "Install app"
4. App installs to home screen
5. Tap installed icon to launch

**iOS (Safari):**
1. Open app in Safari mobile
2. Tap Share button
3. Tap "Add to Home Screen"
4. Enter name
5. App installs to home screen
6. Tap installed icon to launch

#### Offline Testing:

**Chrome DevTools Method:**
1. Open DevTools (F12)
2. Go to Application → Service Workers
3. Check "Offline" checkbox
4. Page should still load (CSS, JS, images cached)

**Real offline test:**
1. Disconnect WiFi/mobile data
2. Reload app
3. App should load from cache
4. UI should display (but API calls will fail gracefully)

---

## Diagnostic Commands

### Check Service Worker Registration:
```javascript
// Run in browser console
navigator.serviceWorker.getRegistrations().then(regs => {
  regs.forEach(reg => console.log('✅ Service Worker:', reg.scope));
});
```

### Check Manifest:
```javascript
// Run in browser console
fetch('/manifest.json').then(r => r.json()).then(m => console.log(JSON.stringify(m, null, 2)));
```

### Check Cache Storage:
```javascript
// Run in browser console
caches.keys().then(names => {
  console.log('Cached stores:', names);
  names.forEach(name => {
    caches.open(name).then(cache => {
      cache.keys().then(requests => {
        console.log(`\n${name}:`, requests.map(r => r.url));
      });
    });
  });
});
```

### Android Camera Permissions Log:
```bash
adb logcat | grep -i "camera\|permission"
```

### iOS Camera Permissions Log:
```bash
# In Xcode console, search for:
# - "AVCaptureDevice"
# - "permission"
# - "camera"
```

---

## Common Fixes

### Camera Not Opening - Android

**Issue**: Camera permission granted but still can't open

**Solutions**:
1. **Clear app cache:**
   ```bash
   adb shell pm clear com.example.messmate
   ```

2. **Rebuild app:**
   ```bash
   flutter clean
   flutter build apk --release
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

3. **Check if another app is using camera**:
   - Close all apps
   - Try camera app first to verify it works
   - Then try MessMate

### Camera Not Opening - iOS

**Issue**: Permission prompt doesn't appear or camera won't open

**Solutions**:
1. **Reinstall app** (iOS caches permission decisions):
   ```bash
   # Delete app from device
   # Close Xcode
   flutter clean
   flutter build ios --release
   # Rebuild in Xcode
   ```

2. **Check iOS version** (requires iOS 11+):
   - Settings → General → About → iOS version

3. **Clear app data**:
   - Settings → MessMate → Delete App
   - Reinstall

### PWA Not Installing

**Issue**: Install button doesn't appear

**Solutions**:
1. **Must use HTTPS** (except localhost):
   - Local: http://localhost:3000 works
   - Production: Must be https://

2. **Check manifest.json is valid**:
   - Must have display: "standalone"
   - Must have icons with sizes
   - Must have start_url: "/"

3. **Clear browser cache**:
   - Chrome: Ctrl+Shift+Delete → All time
   - Reload page

4. **Verify in DevTools**:
   - F12 → Application → Manifest
   - Should show all fields without errors
   - F12 → Application → Service Workers
   - Should show registered worker

---

## After Fixes: Testing Flow

1. **Build fresh:**
   ```bash
   flutter clean
   flutter pub get
   flutter build web --release
   flutter build apk --release  # or ios
   ```

2. **Deploy:**
   ```bash
   git add -A
   git commit -m "Fix camera and PWA issues"
   git push origin main
   # Vercel auto-deploys web
   ```

3. **Test complete flow:**
   - **Admin**: Generate QR code
   - **Student (Android)**: Install app, open, scan QR → should work
   - **Student (iOS)**: Install app, open, scan QR → should work
   - **Student (Web)**: Use manual input fallback
   - **PWA**: Install app to home screen → should work offline

---

## If Issues Persist

**Enable Debug Logging:**

Add to qr_scanner_screen.dart:
```dart
if (_isMobile) {
  try {
    controller = MobileScannerController(
      autoStart: true,
      returnImage: false,
    );
    print("📱 [DEBUG] Camera initialized");
    print("📱 [DEBUG] MobileScannerController created successfully");
  } catch (e) {
    print("❌ [ERROR] Camera init failed: $e");
    print("❌ [STACKTRACE] ${StackTrace.current}");
    _isMobile = false;
  }
}
```

**Collect logs:**
```bash
# Android
adb logcat MessMate:V *:S > logs_android.txt

# iOS
# Connect Xcode and copy console output
```

**Share logs when reporting issues** with:
- Device model
- OS version
- App version
- Exact steps to reproduce
