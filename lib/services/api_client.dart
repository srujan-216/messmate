import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/login_screen.dart';

/// Re-exported so services that annotate `http.Response` keep compiling
/// after they swap their import over to this file.
export 'package:http/http.dart' show Response;

/// Thrown when the server says the token is no longer good.
///
/// Screens do not need to catch this -- by the time it is thrown the user
/// is already on their way back to the login screen. It exists so an
/// expired session is distinguishable from a network failure in logs and
/// in any error UI that happens to still be mounted.
class SessionExpiredException implements Exception {
  final String message;

  SessionExpiredException([
    this.message = "Your session expired. Please log in again.",
  ]);

  @override
  String toString() => message;
}

/// Owns what happens when a token dies.
///
/// WHY THIS EXISTS
/// Every service used to treat a 401 exactly like a network error: throw
/// a generic message, show a Retry button. Retrying sent the same dead
/// token, so the screen was a dead end and the only way out was force
/// closing the app. A 401 is recoverable -- it just needs the stored
/// credentials cleared and the user put back at the login screen.
class Session {
  /// Wired into MaterialApp in main.dart so we can navigate from here,
  /// where there is no BuildContext.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Guards against a burst of parallel requests all 401ing at once and
  /// each trying to push the login screen.
  static bool _expiring = false;

  static Future<void> expire() async {
    if (_expiring) return;
    _expiring = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      final navigator = navigatorKey.currentState;
      if (navigator == null) return;

      await navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );

      final messengerContext = navigatorKey.currentContext;
      if (messengerContext != null && messengerContext.mounted) {
        ScaffoldMessenger.of(messengerContext).showSnackBar(
          const SnackBar(
            content: Text("Your session expired. Please log in again."),
          ),
        );
      }
    } finally {
      _expiring = false;
    }
  }
}

/// Inspect every response on its way back to a service.
Future<http.Response> _guard(Future<http.Response> pending) async {
  final response = await pending;

  if (response.statusCode == 401) {
    // Not awaited: the service's caller should get its exception now
    // rather than after a navigation animation.
    Session.expire();
    throw SessionExpiredException();
  }

  return response;
}

// ---------------------------------------------------------------------
// Same signatures as package:http, so a service only has to change which
// file its `as http` import points at.
// ---------------------------------------------------------------------

Future<http.Response> get(Uri url, {Map<String, String>? headers}) =>
    _guard(http.get(url, headers: headers));

Future<http.Response> post(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) =>
    _guard(http.post(url, headers: headers, body: body, encoding: encoding));

Future<http.Response> put(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) =>
    _guard(http.put(url, headers: headers, body: body, encoding: encoding));

Future<http.Response> patch(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) =>
    _guard(http.patch(url, headers: headers, body: body, encoding: encoding));

Future<http.Response> delete(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) =>
    _guard(http.delete(url, headers: headers, body: body, encoding: encoding));