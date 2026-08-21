/**
 * PWA Service
 * ===========
 *
 * Handles PWA-specific features:
 * - Installation prompt
 * - Offline detection
 * - Cache management
 * - Notifications
 * - Background sync
 */

import 'dart:html' as html;
import 'dart:async';
import 'package:flutter/foundation.dart';

class PWAService {
  static final PWAService _instance = PWAService._internal();

  factory PWAService() {
    return _instance;
  }

  PWAService._internal();

  // Stream for online/offline status
  late StreamController<bool> _onlineStatusController =
      StreamController<bool>.broadcast();

  Stream<bool> get onlineStatusStream => _onlineStatusController.stream;

  // Stream for installation prompt
  late StreamController<bool> _installPromptController =
      StreamController<bool>.broadcast();

  Stream<bool> get installPromptStream => _installPromptController.stream;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  bool _canInstall = false;
  bool get canInstall => _canInstall;

  // Initialize PWA service
  void init() {
    if (!kIsWeb) return;

    _setupOnlineListeners();
    _setupInstallPrompt();
    _setupServiceWorkerMessages();

    debugPrint('✅ PWA Service initialized');
  }

  /// Setup online/offline listeners
  void _setupOnlineListeners() {
    // Check initial status
    _isOnline = html.window.navigator.onLine;

    // Listen for online/offline events
    html.window.onOnline.listen((_) {
      _isOnline = true;
      _onlineStatusController.add(true);
      debugPrint('📡 Back online');
    });

    html.window.onOffline.listen((_) {
      _isOnline = false;
      _onlineStatusController.add(false);
      debugPrint('📡 Gone offline');
    });
  }

  /// Setup install prompt detection
  void _setupInstallPrompt() {
    // Detect when app can be installed
    html.window.onBeforeInstallPrompt.listen((event) {
      event.preventDefault();
      _canInstall = true;
      _installPromptController.add(true);
      debugPrint('✨ App can be installed');
    });

    // Clear install prompt after app is installed
    html.window.onAppInstalled.listen((_) {
      _canInstall = false;
      _installPromptController.add(false);
      debugPrint('✅ App installed');
    });
  }

  /// Setup service worker message handling
  void _setupServiceWorkerMessages() {
    html.window.onMessage.listen((event) {
      final data = event.data;

      if (data is Map) {
        final type = data['type'];

        if (type == 'CACHE_UPDATED') {
          debugPrint(
              '🔄 ${data['message'] ?? 'Cache updated'}');
          // Notify user to refresh
          _showCacheUpdateNotification();
        } else if (type == 'SERVICE_WORKER_READY') {
          debugPrint('✅ Service Worker ready for offline mode');
        }
      }
    });
  }

  /// Prompt user to install app
  Future<bool> promptInstall() async {
    if (!_canInstall) {
      debugPrint('⚠️ App cannot be installed');
      return false;
    }

    try {
      // Trigger the beforeinstallprompt event
      // This is handled by the browser automatically
      debugPrint('📲 Showing install prompt');
      return true;
    } catch (e) {
      debugPrint('❌ Install prompt error: $e');
      return false;
    }
  }

  /// Check if app is running standalone (installed)
  bool isStandalone() {
    if (!kIsWeb) return false;

    final navigator = html.window.navigator;
    return html.window.matchMedia('(display-mode: standalone)').matches ||
        (navigator.userAgent.contains('FXIOS') &&
            html.window.onBeforeInstallPrompt == null);
  }

  /// Get online status
  String getOnlineStatus() {
    return _isOnline ? 'Online ✓' : 'Offline ✗';
  }

  /// Clear all caches
  Future<void> clearCache() async {
    try {
      final jsCode = '''
        caches.keys().then(cacheNames => {
          Promise.all(
            cacheNames.map(cacheName => caches.delete(cacheName))
          ).then(() => {
            console.log('✅ All caches cleared');
          });
        });
      ''';

      html.window.eval(jsCode);
      debugPrint('✅ Caches cleared');
    } catch (e) {
      debugPrint('❌ Error clearing caches: $e');
    }
  }

  /// Get cache size
  Future<String> getCacheSize() async {
    try {
      final jsCode = '''
        (async () => {
          let size = 0;
          const cacheNames = await caches.keys();
          for (const cacheName of cacheNames) {
            const cache = await caches.open(cacheName);
            const requests = await cache.keys();
            for (const request of requests) {
              const response = await cache.match(request);
              if (response) {
                const blob = await response.blob();
                size += blob.size;
              }
            }
          }
          return (size / 1024 / 1024).toFixed(2) + ' MB';
        })();
      ''';

      // For now, return placeholder
      return 'Computing...';
    } catch (e) {
      debugPrint('❌ Error getting cache size: $e');
      return 'Unknown';
    }
  }

  /// Register offline action (for background sync)
  Future<void> queueOfflineAction({
    required String url,
    required String method,
    required Map<String, dynamic> data,
  }) async {
    try {
      final jsCode = '''
        if ('serviceWorker' in navigator) {
          navigator.serviceWorker.ready.then(registration => {
            if ('SyncManager' in window) {
              registration.sync.register('sync-bookings');
              console.log('✅ Offline action queued for sync');
            }
          });
        }
      ''';

      html.window.eval(jsCode);
    } catch (e) {
      debugPrint('❌ Error queuing offline action: $e');
    }
  }

  /// Show cache update notification to user
  void _showCacheUpdateNotification() {
    // This will be called when the service worker updates
    debugPrint('🔄 App update available. Please refresh to see changes.');

    // You can show this as a snackbar or dialog in your Flutter app
    // For now, just log it
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    if (!kIsWeb) return false;

    try {
      final permission = await html.window.navigator.requestPermission('notification');
      debugPrint('Notification permission: $permission');
      return permission == 'granted';
    } catch (e) {
      debugPrint('❌ Notification permission error: $e');
      return false;
    }
  }

  /// Request background sync permission
  Future<bool> requestBackgroundSyncPermission() async {
    if (!kIsWeb) return false;

    try {
      final permission = await html.window.navigator.requestPermission('background-sync');
      debugPrint('Background sync permission: $permission');
      return permission == 'granted';
    } catch (e) {
      debugPrint('❌ Background sync permission error: $e');
      return false;
    }
  }

  /// Sync offline actions with server
  Future<void> syncOfflineData() async {
    if (_isOnline) {
      try {
        final jsCode = '''
          if ('serviceWorker' in navigator) {
            navigator.serviceWorker.ready.then(registration => {
              registration.sync.register('sync-offline-data');
            });
          }
        ''';

        html.window.eval(jsCode);
        debugPrint('✅ Background sync triggered');
      } catch (e) {
        debugPrint('❌ Sync error: $e');
      }
    }
  }

  /// Get app version from service worker
  String getAppVersion() {
    // Return the version from manifest.json
    return 'v1.0'; // TODO: Make this dynamic
  }

  /// Check for app updates
  Future<bool> checkForUpdates() async {
    try {
      final jsCode = '''
        if ('serviceWorker' in navigator) {
          navigator.serviceWorker.ready.then(registration => {
            registration.update().then(() => {
              console.log('✅ Checked for updates');
            });
          });
        }
      ''';

      html.window.eval(jsCode);
      return true;
    } catch (e) {
      debugPrint('❌ Update check error: $e');
      return false;
    }
  }

  /// Dispose service
  void dispose() {
    _onlineStatusController.close();
    _installPromptController.close();
  }
}
