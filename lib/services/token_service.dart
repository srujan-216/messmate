import 'dart:convert';

// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

class TokenService {
  /// GET /api/tokens/me/summary?month=YYYY-MM
  ///
  /// Returns per meal type:
  ///   allocated  total given by the admin this month
  ///   booked     meals booked (a token was activated)
  ///   used       redeemed at the counter
  ///   unused     booked but not eaten -- the token is spent
  ///   pending    booked, day not finished yet
  ///   remaining  inactive tokens still in the wallet
  static Future<Map<String, dynamic>> getSummary({
    required String token,
    String? month,
    String? week,
    String? from,
    String? to,
  }) async {
    final query = (from != null && to != null)
        ? "?from=$from&to=$to"
        : week != null
            ? "?week=$week"
            : month == null
                ? ""
                : "?month=$month";

    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/tokens/me/summary$query"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Failed to load token summary");
  }

  /// GET /api/tokens/me/unused?month=YYYY-MM
  ///
  /// Day-by-day list of meals booked and then skipped.
  static Future<Map<String, dynamic>> getUnused({
    required String token,
    String? month,
    String? week,
    String? from,
    String? to,
  }) async {
    final query = (from != null && to != null)
        ? "?from=$from&to=$to"
        : week != null
            ? "?week=$week"
            : month == null
                ? ""
                : "?month=$month";

    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/tokens/me/unused$query"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Failed to load unused meals");
  }
}