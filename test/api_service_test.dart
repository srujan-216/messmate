import 'package:test/test.dart';
import 'package:messmate/services/api_service_new.dart';

void main() {
  group('ApiService', () {
    late ApiService apiService;

    setUp(() {
      apiService = ApiService();
      apiService.init(apiBaseUrl: 'http://localhost:5000');
    });

    test('Token management works', () {
      apiService.setToken('test_token');
      expect(apiService.getToken(), 'test_token');
      apiService.clearToken();
      expect(apiService.getToken(), null);
    });

    test('ApiException contains message', () {
      final e = ApiException('Test error', statusCode: 404);
      expect(e.message, 'Test error');
      expect(e.statusCode, 404);
    });
  });
}
