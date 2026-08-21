import 'dart:convert';
import 'package:flutter/foundation.dart';

// Routed through api_client so a 401 clears the session and returns
// the user to login instead of dead-ending on a Retry button.
import 'api_client.dart' as http;

import '../constants/api_constants.dart';

class ApiService {  // =========================================================
  // HELPER - DECODE RESPONSE
  // =========================================================

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      if (response.body.trim().isEmpty) {
        return {};
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (error) {
      return {};
    }
  }

  // =========================================================
  // LOGIN
  // Admin or Student
  // =========================================================

  static Future<Map<String, dynamic>> login({
    required String userId,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.host}/api/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'userId': userId.trim(),
          'password': password,
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Login failed',
      };
    } catch (error) {
      debugPrint("Login Error: $error");

      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // =========================================================
  // CHANGE PASSWORD
  // =========================================================

  static Future<Map<String, dynamic>> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(
          '${ApiConstants.host}/api/auth/change-password',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Password change failed',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // SAVE / UPDATE MESS MENU
  // Admin only
  // =========================================================

  static Future<Map<String, dynamic>> saveMenu({
    required String token,
    required String date,
    required List<String> breakfast,
    required List<String> lunch,
    required List<String> snacks,
    required List<String> dinner,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.host}/api/menu'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'date': date,
          'breakfast': breakfast,
          'lunch': lunch,
          'snacks': snacks,
          'dinner': dinner,
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to save mess menu',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // GET MESS MENU BY DATE
  // Student or Admin
  // =========================================================

  static Future<Map<String, dynamic>> getMenuByDate({
    required String token,
    required String date,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.host}/api/menu/$date',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to fetch mess menu',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // WEEKLY MENU TEMPLATE
  // Admin only
  //
  // The menu that repeats every week, one entry per weekday. A menu
  // saved against a specific DATE always wins over this; the template is
  // what fills in every ordinary day so nobody retypes Monday's menu
  // every Monday.
  // =========================================================

  static Future<Map<String, dynamic>> getMenuTemplate({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.host}/api/menu/template',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to fetch the weekly menu',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  /// [weekday] is 0 for Sunday through 6 for Saturday.
  static Future<Map<String, dynamic>> saveMenuTemplateDay({
    required String token,
    required int weekday,
    required List<String> breakfast,
    required List<String> lunch,
    required List<String> snacks,
    required List<String> dinner,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(
          '${ApiConstants.host}/api/menu/template',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'weekday': weekday,
          'breakfast': breakfast,
          'lunch': lunch,
          'snacks': snacks,
          'dinner': dinner,
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to save the weekly menu',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // REMOVE A DATE'S OWN MENU
  // Admin only. The date then follows the weekly template again.
  // =========================================================

  static Future<Map<String, dynamic>> deleteMenuByDate({
    required String token,
    required String date,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse(
          '${ApiConstants.host}/api/menu/$date',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to remove the menu',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // CREATE STUDENT
  // Admin only
  // =========================================================

  static Future<Map<String, dynamic>> createStudent({
    required String token,
    required String fullName,
    required String rollNumber,
    String? phone,
    String? hostelRoomNumber,
    String? department,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${ApiConstants.host}/api/admin/students',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'fullName': fullName.trim(),
          'rollNumber': rollNumber.trim(),
          'phone': phone?.trim(),
          'hostelRoomNumber':
              hostelRoomNumber?.trim(),
          'department': department?.trim(),
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 201) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to create student',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // GET ALL STUDENTS
  // Admin only
  // =========================================================

  static Future<Map<String, dynamic>> getStudents({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConstants.host}/api/admin/students',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to fetch students',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // ACTIVATE / DEACTIVATE STUDENT
  // Admin only
  // =========================================================

  static Future<Map<String, dynamic>>
      updateStudentStatus({
    required String token,
    required String userId,
    required bool isActive,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse(
          '${ApiConstants.host}/api/admin/students/$userId/status',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'isActive': isActive,
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to update student status',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }

  // =========================================================
  // RESET STUDENT PASSWORD
  // Admin only
  // =========================================================

  static Future<Map<String, dynamic>>
      resetStudentPassword({
    required String token,
    required String userId,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(
          '${ApiConstants.host}/api/admin/students/$userId/reset-password',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = _decodeResponse(response);

      if (response.statusCode == 200) {
        return {
          'success': true,
          ...data,
        };
      }

      return {
        'success': false,
        'message':
            data['message']?.toString() ??
            'Unable to reset student password',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Unable to connect to the server',
      };
    }
  }
}