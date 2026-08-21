import 'dart:convert';

// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

class MealService {
  static const String baseUrl = ApiConstants.baseUrl;

  static const List<String> _weekdays = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  /// Backend returns dates as dd/MM/yyyy (IST). Work out the weekday name
  /// so DisplayQRScreen still gets the `day` it expects.
  static String _dayNameFrom(String? ddMMyyyy) {
    if (ddMMyyyy == null) return "";

    final parts = ddMMyyyy.split("/");
    if (parts.length != 3) return "";

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) return "";

    // DateTime.weekday: 1 = Monday ... 7 = Sunday
    return _weekdays[DateTime(year, month, day).weekday - 1];
  }

  static Future<Map<String, dynamic>> redeemMeal({
    required String token,
    required String mealName,
    required String qrToken,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/meals/redeem"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "mealName": mealName,
        "qrToken": qrToken,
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

  /// Starts a meal session and returns its QR token.
  ///
  /// Hits /meals/start-session. The old /meals/generate endpoint was a
  /// duplicate of this with a different token scheme and no route
  /// registered -- it 404'd. Method name kept so callers don't change.
  ///
  /// The response is normalised into a `mealSession` object so
  /// GenerateMealQRScreen and DisplayQRScreen keep working unchanged.
  static Future<Map<String, dynamic>> generateMealQR({
    required String token,
    required String mealName,
    required String sessionDate,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/meals/start-session"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "meal": mealName,
        "sessionDate": sessionDate,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final session = data["data"] ?? {};
      final returnedDate = session["sessionDate"] ?? sessionDate;

      return {
        "success": true,
        "data": {
          "mealSession": {
            "sessionId": session["sessionId"],
            "mealName": session["meal"] ?? mealName,
            "qrToken": session["sessionToken"],
            "sessionDate": returnedDate,
            "day": _dayNameFrom(returnedDate),
          },
        },
      };
    }

    return {
      "success": false,
      "message": data["message"] ?? "Something went wrong",
    };
  }

  static Future<Map<String, dynamic>> getCurrentMeal({
    required String token,
    required String mealName,
    required String sessionDate,
  }) async {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/meals/current?mealName=$mealName&sessionDate=$sessionDate",
      ),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    return {
      "success": false,
      "message": data["message"] ?? "Something went wrong",
    };
  }

  static Future<Map<String, dynamic>> endMealSession({
    required String token,
    required String mealName,
    required String sessionDate,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/meals/end"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "mealName": mealName,
        "sessionDate": sessionDate,
      }),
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

  static Future<Map<String, dynamic>> getMealHistory({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse("$baseUrl/meals/history"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    return {
      "success": false,
      "message": data["message"] ?? "Something went wrong",
    };
  }

  static Future<Map<String, dynamic>> getAdminOverview({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/meals/admin-overview'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    throw Exception(data['message'] ?? 'Failed to load overview');
  }

  // getPurchases() removed -- it hit /admin/purchases, a leftover from the
  // abandoned payment version. That route does not exist.

  static Future<Map<String, dynamic>> getRecentRedemptions({
    required String token,
    required String date,
  }) async {
    final response = await http.get(
      Uri.parse("$baseUrl/admin/redemptions?date=$date"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    throw Exception(data["message"] ?? "Failed to load Daily Meal Register");
  }

  static Future<Map<String, dynamic>> getAdminMealHistory({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse("$baseUrl/meals/admin-history"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) return data;

    throw Exception(data["message"] ?? "Failed to load meal history");
  }
}