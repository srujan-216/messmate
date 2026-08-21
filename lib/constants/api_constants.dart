import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Single source of truth for where the backend lives.
///
/// Reads from .env files:
///   - .env.development (http://localhost:5000)
///   - .env.production (https://messmate-backend-htmb.onrender.com)
///
/// Fallback for local development if no env file is loaded.
class ApiConstants {
  static String get host {
    final envUrl = dotenv.env['API_URL'];
    if (envUrl != null && envUrl.isNotEmpty) {
      return envUrl;
    }
    // Fallback for development
    return 'http://localhost:5000';
  }

  /// REST base, e.g. http://localhost:5000/api
  static String get baseUrl => '$host/api';

  /// Socket.IO endpoint -- no /api suffix.
  static String get socketUrl => dotenv.env['SOCKET_URL'] ?? host;
}

