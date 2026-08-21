import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/api_service_new.dart';

class AuthProvider extends ChangeNotifier {
  // Using AppProvider instead - this is legacy
  late final AuthService _authService;

  UserModel? _user;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  UserModel? get user => _user;

  Future<bool> login({
    required String userId,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.login(userId, password);

      _user = user;

      final prefs = await SharedPreferences.getInstance();

      // Token is already stored by AuthService in secure storage
      await prefs.setString(
        "role",
        user.role,
      );

      await prefs.setString(
        "userId",
        user.id,
      );

      await prefs.setString(
        "fullName",
        user.name,
      );

      await prefs.setString(
        "email",
        user.email,
      );

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    _user = null;

    notifyListeners();
  }
}