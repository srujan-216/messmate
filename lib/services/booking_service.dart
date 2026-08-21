import 'dart:convert';
// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

/// Thrown when the server rejects a booking because the student has run out
/// of inactive tokens. [short] lists which meals were short.
class InsufficientTokensException implements Exception {
  final String message;
  final List<String> short;

  InsufficientTokensException(this.message, this.short);

  @override
  String toString() => message;
}

class BookingService {
  /// GET /api/bookings/tomorrow
  ///
  /// Returns:
  ///   bookingDate  "01/08/2026"
  ///   bookingOpen  false once 22:30 IST has passed
  ///   cutoff       "22:30 IST"
  ///   booking      null, or { breakfast, lunch, snacks, dinner, ... }
  ///   wallet       { breakfastTokens, lunchTokens, snacksTokens, dinnerTokens }
  static Future<Map<String, dynamic>> getTomorrow(String token) async {
    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/bookings/tomorrow"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Failed to load booking");
  }

  /// POST /api/bookings
  ///
  /// Send all four booleans every time -- the server diffs against the
  /// existing booking, spends a token for each newly ticked meal and
  /// returns one for each un-ticked meal.
  static Future<Map<String, dynamic>> save({
    required String token,
    required bool breakfast,
    required bool lunch,
    required bool snacks,
    required bool dinner,
  }) async {
    // Get tomorrow's date in ISO format
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final date = tomorrow.toIso8601String().split('T')[0];

    final response = await http.post(
      Uri.parse("${ApiConstants.baseUrl}/bookings"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "date": date,
        "breakfast": breakfast,
        "lunch": lunch,
        "snacks": snacks,
        "dinner": dinner,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (data["success"] == true) return Map<String, dynamic>.from(data);
    }

    // Ran out of tokens -- surface which meals so the UI can point at them.
    if (response.statusCode == 400 && data["short"] != null) {
      throw InsufficientTokensException(
        data["message"] ?? "Not enough tokens",
        List<String>.from(data["short"]),
      );
    }

    throw Exception(data["message"] ?? "Failed to save booking");
  }
}