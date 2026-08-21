import 'dart:convert';

// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

class WalletService {
  /// GET /api/wallet
  ///
  /// Returns the whole payload, not just the wallet, because the dashboard
  /// needs today's meal statuses too:
  ///
  ///   wallet      inactive token counts
  ///   today       per-meal status for today (AVAILABLE / REDEEMED / ...)
  ///   readyCount  how many meals can be collected right now
  ///   tomorrow    what is booked, and whether booking is still open
  static Future<Map<String, dynamic>> getWallet(String token) async {
    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/wallet"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["success"] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Failed to load wallet");
  }
}