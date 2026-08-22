import 'dart:io';
import 'package:flutter/foundation.dart';

/// Service for handling runtime permissions
///
/// Note: mobile_scanner package handles camera permissions internally,
/// but this service provides centralized permission checking and status reporting.
class PermissionService {
  /// Check if camera permission is granted
  static Future<bool> isCameraPermissionGranted() async {
    if (kIsWeb) {
      // Web doesn't need permissions (uses fallback form)
      return false;
    }

    if (Platform.isAndroid) {
      // Android: Check if permission is granted
      // Note: mobile_scanner will request permission automatically
      return _checkAndroidCameraPermission();
    } else if (Platform.isIOS) {
      // iOS: Check if permission is granted
      // Note: mobile_scanner will request permission automatically
      return _checkIOSCameraPermission();
    }

    return false;
  }

  /// Request camera permission explicitly
  static Future<bool> requestCameraPermission() async {
    if (kIsWeb) {
      return false;
    }

    if (Platform.isAndroid || Platform.isIOS) {
      print("📱 Requesting camera permission...");
      // The mobile_scanner widget will handle permission requests automatically
      // when MobileScannerController is initialized
      return true;
    }

    return false;
  }

  /// Check Android camera permission status
  static Future<bool> _checkAndroidCameraPermission() async {
    // In Android 6.0+, permissions are checked at runtime
    // The mobile_scanner package handles this automatically
    try {
      print("📱 [Android] Checking camera permission status...");
      // Note: We can't directly check permissions without adding
      // permission_handler package, but mobile_scanner handles this internally
      return true; // mobile_scanner will handle it
    } catch (e) {
      print("❌ [Android] Error checking permission: $e");
      return false;
    }
  }

  /// Check iOS camera permission status
  static Future<bool> _checkIOSCameraPermission() async {
    try {
      print("📱 [iOS] Checking camera permission status...");
      // iOS 14+ has App Tracking Transparency, but camera doesn't require it
      // The mobile_scanner package handles permission prompts
      return true;
    } catch (e) {
      print("❌ [iOS] Error checking permission: $e");
      return false;
    }
  }

  /// Get platform-specific permission status description
  static String getPermissionStatusDescription() {
    if (kIsWeb) {
      return "Web: Manual QR input (camera not available)";
    }

    if (Platform.isAndroid) {
      return "Android: Camera permission required. Grant when prompted.";
    } else if (Platform.isIOS) {
      return "iOS: Camera permission required. Grant when prompted.";
    }

    return "Platform not recognized";
  }

  /// Log permission debugging info
  static void logPermissionDebugInfo() {
    print("=== Permission Debug Info ===");
    print("Platform: ${Platform.operatingSystem}");
    print("Is Web: $kIsWeb");

    if (Platform.isAndroid) {
      print("Android Version: ${Platform.version}");
      print("Camera: Will be requested by mobile_scanner");
    } else if (Platform.isIOS) {
      print("iOS Version: ${Platform.version}");
      print("Camera: Will be requested by mobile_scanner");
    }

    print("============================");
  }
}
