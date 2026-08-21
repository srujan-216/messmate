import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Single source of truth for where the backend lives.
///
/// For web: Uses production URL (https://messmate-backend-htmb.onrender.com)
/// For mobile/local: Reads from .env files or falls back to localhost
class ApiConstants {
  static String get host {
    // On web, always use production backend
    if (kIsWeb) {
      return 'https://messmate-backend-htmb.onrender.com';
    }

    // For mobile/desktop, try environment variable first
    final envUrl = dotenv.env['API_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      return envUrl;
    }

    // Fallback for local development
    return 'http://localhost:5000';
  }

  /// REST base, e.g. http://localhost:5000/api
  static String get baseUrl => '$host/api';

  /// Socket.IO endpoint -- no /api suffix.
  static String get socketUrl {
    if (kIsWeb) {
      return 'https://messmate-backend-htmb.onrender.com';
    }
    return dotenv.env['SOCKET_URL'] ?? host;
  }
}

