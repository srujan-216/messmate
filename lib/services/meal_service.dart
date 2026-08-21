import 'dart:convert';

// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

class MealService {
  static String get baseUrl => ApiConstants.baseUrl;

  static const List<String> _weekdays = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  /// Backend returns dates as ISO (2026-08-22T00:00:00.000Z) or dd/MM/yyyy.
  /// Work out the weekday name so DisplayQRScreen gets the `day` it expects.
  static String _dayNameFrom(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "";

    try {
      DateTime date;

      // Try ISO format first (2026-08-22T00:00:00.000Z)
      if (dateString.contains("T")) {
        date = DateTime.parse(dateString);
      } else {
        // Try dd/MM/yyyy format
        final parts = dateString.split("/");
        if (parts.length != 3) return "";

        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);

        if (day == null || month == null || year == null) return "";
        date = DateTime(year, month, day);
      }

      // DateTime.weekday: 1 = Monday ... 7 = Sunday
      return _weekdays[date.weekday - 1];
    } catch (e) {
      print("Error parsing date: $dateString - $e");
      return "";
    }
  }

  static Future<Map<String, dynamic>> redeemMeal({
    required String token,
    required String qrCode,
    required String mealType,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/redemptions"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "qrCode": qrCode,
        "mealType": mealType,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {"success": true, "data": data};
    }

    return {
      "success": false,
      "message": data["message"] ?? "Something went wrong",
    };
  }

  /// Starts a meal session and returns its QR code.
  static Future<Map<String, dynamic>> generateMealQR({
    required String token,
    required String mealType,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/meals/start-session"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "mealType": mealType,
      }),
    );

    final data = jsonDecode(response.body);
    print("🔵 generateMealQR response: $data");

    if (response.statusCode == 200 || response.statusCode == 201) {
      final session = data["session"] ?? {};
      print("🔵 session object: $session");
      print("🔵 qrCode value: ${session["qrCode"]}");

      final returnedDate = session["date"] ?? DateTime.now().toString();

      return {
        "success": true,
        "data": {
          "mealSession": {
            "sessionId": session["_id"],
            "mealName": session["mealType"],
            "qrToken": session["qrCode"],
            "sessionDate": returnedDate,
            "day": _dayNameFrom(returnedDate),
          },
        },
      };
    }

    print("🔴 generateMealQR failed with status ${response.statusCode}");
    return {
      "success": false,
      "message": data["message"] ?? "Something went wrong",
    };
  }

static Future<Map<String, dynamic>> endMealSession({
    required String token,
    required String sessionId,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/meals/end-session/$sessionId"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {"success": true, "data": data};
    }

    return {
      "success": false,
      "message": data["message"] ?? "Something went wrong",
    };
  }

static Future<Map<String, dynamic>> getAdminOverview({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/stats'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    throw Exception(data['message'] ?? 'Failed to load overview');
  }

  static Future<Map<String, dynamic>> getRecentRedemptions({
    required String token,
    required String date,
  }) async {
    final response = await http.get(
      Uri.parse("$baseUrl/reports/daily?date=$date"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    throw Exception(data["message"] ?? "Failed to load Daily Meal Register");
  }

}