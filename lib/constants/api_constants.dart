/// Single source of truth for where the backend lives.
///
/// Run against a different machine without editing code:
///   flutter run --dart-define=MESSMATE_HOST=http:// 192.168.1.62:5000
///
/// Replaces the three hardcoded IPs that used to live in api_service.dart,
/// meal_service.dart and display_qr_screen.dart -- the socket one pointed at
/// a different machine than the API, which is why the live redemption
/// counter never updated.
class ApiConstants {
  static const String host = String.fromEnvironment(
    'MESSMATE_HOST',
    defaultValue: 'http:// 192.168.1.62:5000',
  );

  /// REST base, e.g. http://192.168.1.62:5000/api
  static const String baseUrl = '$host/api';

  /// Socket.IO endpoint -- no /api suffix.
  static const String socketUrl = host;
}

