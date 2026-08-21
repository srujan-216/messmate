# Mobile QR Scanner Setup & Testing Guide

## Prerequisites

### Android
- Minimum API Level: 21 (Android 5.0)
- Permissions in `android/app/src/main/AndroidManifest.xml`: ✅ Already configured
  - `android.permission.CAMERA` - Required for camera access

### iOS
- Minimum iOS Version: 11.0
- Permissions in `ios/Runner/Info.plist`: ✅ Already configured
  - `NSCameraUsageDescription` - Camera access prompt text

## Building for Android

```bash
# Build debug APK
flutter build apk

# Or for release
flutter build apk --release

# Install on connected device
flutter install
```

## Building for iOS

```bash
# Build for iOS (debug)
flutter build ios

# Or for release
flutter build ipa --release

# Then use Xcode to deploy
open ios/Runner.xcworkspace
```

## Testing the QR Scanner

### Step 1: Admin Setup
1. Login as admin account
2. Go to "Mess Counter" → "Generate Meal QR"
3. Select a meal (e.g., Lunch)
4. Click "Generate QR"
5. A QR code will display (format: `MEAL_LUNCH_timestamp_uuid`)

### Step 2: Student Scanner (Mobile)
1. Login as student account
2. Tap "Redeem Meal"
3. Grant camera permission when prompted
4. Camera should activate automatically
5. Point camera at the QR code displayed on admin screen
6. When detected, the app will automatically process the redemption

### Step 3: Verify Success
- Student should see: "Meal redeemed successfully! Remaining tokens: X"
- Admin counter should update with new redemption count
- Student token balance should decrease by 1

## Troubleshooting

### Camera Won't Open (Android/iOS)

**Issue**: Camera screen shows error or blank

**Solutions**:
1. **Check permissions**:
   - Android: Settings → Apps → MessMate → Permissions → Grant Camera
   - iOS: Settings → MessMate → Camera → Allow

2. **Try manual input**: If camera fails, you can manually type the QR code
   - Error screen shows "Manual Input" button
   - Paste or type the QR code value: `MEAL_LUNCH_...`

3. **Check logs**:
   ```bash
   flutter logs
   ```
   Look for messages starting with `📱`, `🔵`, `🔴`

### QR Code Not Scanning

**Issue**: Camera is open but QR code not detected

**Solutions**:
1. **Lighting**: Ensure good lighting on the QR code
2. **Distance**: Hold phone 15-30cm away from QR code
3. **Angle**: Point camera straight at the code
4. **QR size**: QR code should be at least 2cm × 2cm

### Redemption Failed After Scan

**Issue**: QR detected but redemption shows error

**Possible causes**:
1. **No tokens**: Student doesn't have any tokens for that meal
2. **Already redeemed**: Student already redeemed this meal today
3. **Backend error**: Backend server not responding

**Fix**: Check student wallet balance and try manual input with the QR code

## Camera Permissions Flow

### Android (Runtime Permissions)
1. User taps "Scan QR" on student account
2. App requests camera permission via system dialog
3. User grants permission
4. Camera opens automatically

### iOS (One-time Permission)
1. User taps "Scan QR" on student account
2. System shows: "MessMate uses the camera to scan QR codes..."
3. User taps "Allow"
4. Camera opens automatically

## Manual Fallback (All Platforms)

If camera doesn't work:
1. Admin reads the QR code value from the screen (e.g., `MEAL_LUNCH_1692345...`)
2. Student opens "Redeem Meal" → "Scan QR Code"
3. If camera fails, tap "Manual Input"
4. Paste/type the QR code value
5. Tap "Redeem Meal"

## Debugging

Enable logs by running:
```bash
flutter run -v
```

Look for these log messages:
- `📱 Mobile camera controller initialized` - Camera ready
- `📱 Detected X barcode(s)` - QR code found
- `📱 Barcode value: MEAL_...` - QR code decoded
- `🔵 Attempting to redeem meal` - Sending to backend
- `🟢 Meal redeemed successfully!` - Success
- `🔴 Redemption error:` - Failed redemption

## Testing Checklist

- [ ] Android: Camera opens and scans QR
- [ ] iOS: Camera opens and scans QR
- [ ] Web: Manual input form works
- [ ] Student gets success message after scan
- [ ] Student tokens decrease after redemption
- [ ] Admin counter shows updated count
- [ ] Error handling shows proper messages
- [ ] Manual input fallback works on mobile
- [ ] Torch/flashlight button works (top-right icon)
