import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service_new.dart';

class AuthService {
  final ApiService apiService;
  final FlutterSecureStorage secureStorage;

  AuthService({required this.apiService, required this.secureStorage});

  Future<UserModel> login(String email, String password) async {
    final response = await apiService.login(email, password);
    await secureStorage.write(key: 'jwt_token', value: response.token);
    await secureStorage.write(key: 'user_id', value: response.user.id);
    apiService.setToken(response.token);
    print('✅ Login: ${response.user.email}');
    return response.user;
  }

  Future<UserModel?> autoLogin() async {
    try {
      final token = await secureStorage.read(key: 'jwt_token');
      if (token == null) return null;
      apiService.setToken(token);
      print('✅ Auto-login');
      return null;
    } catch (e) {
      print('⚠️ Auto-login failed');
      return null;
    }
  }

  Future<void> logout() async {
    try { await apiService.logout(); } catch (e) { }
    await secureStorage.delete(key: 'jwt_token');
    await secureStorage.delete(key: 'user_id');
    apiService.clearToken();
    print('✅ Logout');
  }

  Future<String?> getToken() => secureStorage.read(key: 'jwt_token');
  Future<bool> isLoggedIn() async => (await getToken()) != null;
}
