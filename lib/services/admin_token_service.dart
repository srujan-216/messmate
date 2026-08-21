import 'dart:convert';

// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

/// Admin-side token operations: weekly allocation, late-booking approval,
/// and the month-end return of unused tokens.
class AdminTokenService {
  static Map<String, String> _headers(String token) => {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      };

  /// GET /api/admin/students
  static Future<List<dynamic>> getStudents(String token) async {
    final response = await http.get(
      Uri.parse("${ApiConstants.host}/api/admin/students"),
      headers: {"Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return List<dynamic>.from(data["students"] ?? []);
    }

    throw Exception(data["message"] ?? "Failed to load students");
  }

  /// POST /api/admin/tokens/allocate
  ///
  /// studentIds: "ALL" or a list of ids. Refuses to allocate the same
  /// student twice for the same week -- returns 409 in that case.
  static Future<Map<String, dynamic>> allocate({
    required String token,
    required dynamic studentIds,
    required int breakfast,
    required int lunch,
    required int snacks,
    required int dinner,

    /// Sunday of the week being allocated, "YYYY-MM-DD".
    ///
    /// Omit for the current week. The server dedupes on this exact date,
    /// so it MUST be the Sunday -- a mid-week date would look like a
    /// different week and let the same students be allocated twice.
    String? weekOf,
  }) async {
    final response = await http.post(
      Uri.parse("${ApiConstants.baseUrl}/admin/tokens/allocate"),
      headers: _headers(token),
      body: jsonEncode({
        "studentIds": studentIds,
        "breakfast": breakfast,
        "lunch": lunch,
        "snacks": snacks,
        "dinner": dinner,
        if (weekOf != null) "weekOf": weekOf,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Allocation failed");
  }

  /// PUT /api/bookings/admin-approve
  ///
  /// NOTE: this route is registered as PUT, not POST.
  /// Activates a token for each newly approved meal.
  static Future<Map<String, dynamic>> approveBooking({
    required String token,
    required String rollNumber,
    required String date, // "today" | "tomorrow" | YYYY-MM-DD
    required Map<String, bool> meals,
  }) async {
    final response = await http.put(
      Uri.parse("${ApiConstants.baseUrl}/bookings/admin-approve"),
      headers: _headers(token),
      body: jsonEncode({
        "rollNumber": rollNumber,
        "date": date,
        "meals": meals,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Approval failed");
  }

  /// POST /api/admin/tokens/reissue-unused
  ///
  /// Pass dryRun: true first to preview. Refuses months that have not
  /// ended, and will not settle the same student twice for a month.
  static Future<Map<String, dynamic>> reissueUnused({
    required String token,
    required String month, // YYYY-MM
    bool dryRun = true,
  }) async {
    final response = await http.post(
      Uri.parse("${ApiConstants.baseUrl}/admin/tokens/reissue-unused"),
      headers: _headers(token),
      body: jsonEncode({
        "month": month,
        "studentIds": "ALL",
        "dryRun": dryRun,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(data["message"] ?? "Reissue failed");
  }
}