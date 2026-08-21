import 'package:flutter/material.dart';
import 'api_service_new.dart';

class ErrorHandler {
  static String getMsg(dynamic e) {
    // If it's already a string, return it directly
    if (e is String) {
      return e;
    }

    if (e is ApiException) {
      return switch (e.statusCode) {
        401 => 'Session expired. Login again.',
        403 => 'Permission denied.',
        404 => 'Not found.',
        429 => 'Too many requests. Try later.',
        500 => 'Server error. Try later.',
        _ => e.message,
      };
    }

    return e.toString();
  }

  static void showError(BuildContext context, dynamic e) {
    final message = getMsg(e);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
