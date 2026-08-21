import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/login_response.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  // Using AppProvider instead - this is legacy
  late final AuthService _authService;

  LoginResponse? _loginResponse;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  LoginResponse? get loginResponse => _loginResponse;

  Future<bool> login({
    required String userId,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authService.login(
        userId: userId,
        password: password,
      );

      _loginResponse = response;

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        "token",
        response.token,
      );

      await prefs.setString(
        "role",
        response.user.role,
      );

      await prefs.setString(
        "userId",
        response.user.userId,
      );

      await prefs.setString(
        "fullName",
        response.user.fullName,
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

    _loginResponse = null;

    notifyListeners();
  }
}