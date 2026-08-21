import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_service_new.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';
import '../services/offline_queue.dart';
import '../services/error_handler.dart';

/// App-wide provider for all services
/// Manages: API, Auth, Socket.IO, Offline Queue
class AppProvider extends ChangeNotifier {
  late final ApiService apiService;
  late final AuthService authService;
  late final SocketService socketService;
  late final OfflineQueue offlineQueue;

  bool isLoading = false;
  String? errorMessage;
  bool isOnline = true;

  AppProvider() {
    _initialize();
    _monitorConnection();
  }

  void _initialize() {
    apiService = ApiService();
    apiService.init();
    
    authService = AuthService(
      apiService: apiService,
      secureStorage: const FlutterSecureStorage(),
    );
    
    socketService = SocketService();
    offlineQueue = OfflineQueue(secureStorage: const FlutterSecureStorage());
  }

  void _monitorConnection() {
    socketService.onConnectionChanged.listen((connected) {
      isOnline = connected;
      notifyListeners();
      
      if (connected) {
        syncOfflineActions();
      }
    });
  }

  /// Login with email and password
  Future<UserModel> login(String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final user = await authService.login(email, password);
      
      // Connect Socket.IO after login
      final token = apiService.getToken();
      if (token != null) {
        socketService.connect(token, 'https://messmate-backend-htmb.onrender.com');
      }

      isLoading = false;
      notifyListeners();
      
      return user;
    } catch (e) {
      isLoading = false;
      errorMessage = ErrorHandler.getMsg(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await authService.logout();
      socketService.disconnect();
      notifyListeners();
    } catch (e) {
      errorMessage = ErrorHandler.getMsg(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await authService.isLoggedIn();
  }

  /// Sync offline actions when back online
  Future<void> syncOfflineActions() async {
    if (!socketService.isConnected || offlineQueue.pendingCount == 0) return;
    
    try {
      final synced = await offlineQueue.syncWhenOnline(apiService);
      if (synced > 0) {
        errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      errorMessage = 'Failed to sync $e';
      notifyListeners();
    }
  }

  /// Add action to offline queue
  Future<void> queueAction(String type, Map<String, dynamic> data) async {
    await offlineQueue.addAction(type, data);
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    socketService.dispose();
    super.dispose();
  }
}
