import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late String baseUrl;
  late String socketUrl;
  String? _jwtToken;

  void init({String? apiBaseUrl, String? socketBaseUrl}) {
    baseUrl = apiBaseUrl ?? dotenv.env['API_URL'] ?? 'http://localhost:5000';
    socketUrl = socketBaseUrl ?? baseUrl;
    print('✅ ApiService: $baseUrl');
  }

  void setToken(String token) => _jwtToken = token;
  void clearToken() => _jwtToken = null;
  String? getToken() => _jwtToken;

  Future<T> get<T>(String path, {T Function(dynamic)? fromJson, bool auth = true}) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      if (auth && _jwtToken != null) headers['Authorization'] = 'Bearer $_jwtToken';
      
      final response = await http.get(Uri.parse('$baseUrl$path'), headers: headers).timeout(const Duration(seconds: 30));
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return fromJson != null ? fromJson(json) : json as T;
      } else if (response.statusCode == 401) {
        clearToken();
        throw ApiException('Unauthorized', statusCode: 401);
      }
      throw ApiException('Error ${response.statusCode}', statusCode: response.statusCode);
    } catch (e) {
      throw ApiException('Error: $e');
    }
  }

  Future<T> post<T>(String path, {dynamic data, T Function(dynamic)? fromJson, bool auth = true}) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      if (auth && _jwtToken != null) headers['Authorization'] = 'Bearer $_jwtToken';
      
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: headers,
        body: data != null ? jsonEncode(data) : null,
      ).timeout(const Duration(seconds: 30));
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        return fromJson != null ? fromJson(json) : json as T;
      }
      throw ApiException('Error ${response.statusCode}', statusCode: response.statusCode);
    } catch (e) {
      throw ApiException('Error: $e');
    }
  }

  // Auth
  Future<LoginResponse> login(String email, String password) =>
    post('/auth/login', data: {'email': email, 'password': password}, fromJson: (j) => LoginResponse.fromJson(j), auth: false);
  
  Future<void> logout() async {
    await post('/auth/logout', auth: true);
    clearToken();
  }

  // Meals
  Future<List<MealModel>> getMeals(DateTime date) =>
    get('/api/meals?date=${date.toIso8601String()}', 
      fromJson: (j) => (j is List) ? j.map((e) => MealModel.fromJson(e)).toList() : [], auth: true);

  // Bookings
  Future<BookingResponse> bookMeal(String mealId) =>
    post('/api/bookings', data: {'mealId': mealId}, fromJson: (j) => BookingResponse.fromJson(j), auth: true);

  // Wallet
  Future<WalletModel> getWallet() =>
    get('/api/wallet', fromJson: (j) => WalletModel.fromJson(j), auth: true);

  // Redemptions
  Future<RedemptionResponse> redeemMeal(String qrCode) =>
    post('/api/redemptions', data: {'qrCode': qrCode}, fromJson: (j) => RedemptionResponse.fromJson(j), auth: true);

  // Admin
  Future<AdminStatsModel> getAdminStats() =>
    get('/api/admin/stats', fromJson: (j) => AdminStatsModel.fromJson(j), auth: true);
}

class LoginResponse {
  final String token;
  final UserModel user;
  LoginResponse({required this.token, required this.user});
  factory LoginResponse.fromJson(Map<String, dynamic> j) =>
    LoginResponse(token: j['token'] ?? '', user: UserModel.fromJson(j['user'] ?? {}));
}

class UserModel {
  final String id, name, email, role;
  UserModel({required this.id, required this.name, required this.email, required this.role});
  factory UserModel.fromJson(Map<String, dynamic> j) =>
    UserModel(id: j['_id'] ?? '', name: j['fullName'] ?? '', email: j['email'] ?? '', role: j['role'] ?? 'student');
}

class MealModel {
  final String id, mealType;
  final DateTime date;
  final int seatsAvailable, seatsBooked;
  MealModel({required this.id, required this.mealType, required this.date, required this.seatsAvailable, required this.seatsBooked});
  factory MealModel.fromJson(Map<String, dynamic> j) => MealModel(
    id: j['_id'] ?? '', mealType: j['mealType'] ?? '', date: DateTime.parse(j['date'] ?? ''),
    seatsAvailable: j['seatsAvailable'] ?? 0, seatsBooked: j['seatsBooked'] ?? 0);
}

class BookingModel {
  final String id, mealId, mealType, status;
  final DateTime bookingDate;
  BookingModel({required this.id, required this.mealId, required this.mealType, required this.bookingDate, required this.status});
  factory BookingModel.fromJson(Map<String, dynamic> j) => BookingModel(
    id: j['_id'] ?? '', mealId: j['mealId'] ?? '', mealType: j['mealType'] ?? '',
    bookingDate: DateTime.parse(j['bookingDate'] ?? ''), status: j['status'] ?? '');
}

class BookingResponse {
  final String message;
  final BookingModel booking;
  BookingResponse({required this.message, required this.booking});
  factory BookingResponse.fromJson(Map<String, dynamic> j) =>
    BookingResponse(message: j['message'] ?? '', booking: BookingModel.fromJson(j['booking'] ?? {}));
}

class WalletModel {
  final int breakfastTokens, lunchTokens, snacksTokens, dinnerTokens;
  int get totalTokens => breakfastTokens + lunchTokens + snacksTokens + dinnerTokens;
  WalletModel({required this.breakfastTokens, required this.lunchTokens, required this.snacksTokens, required this.dinnerTokens});
  factory WalletModel.fromJson(Map<String, dynamic> j) => WalletModel(
    breakfastTokens: j['breakfastTokens'] ?? 0, lunchTokens: j['lunchTokens'] ?? 0,
    snacksTokens: j['snacksTokens'] ?? 0, dinnerTokens: j['dinnerTokens'] ?? 0);
}

class TransactionModel {
  final String id, type, mealType;
  final int amount;
  final DateTime createdAt;
  TransactionModel({required this.id, required this.type, required this.amount, required this.mealType, required this.createdAt});
  factory TransactionModel.fromJson(Map<String, dynamic> j) => TransactionModel(
    id: j['_id'] ?? '', type: j['type'] ?? '', amount: j['amount'] ?? 0,
    mealType: j['mealType'] ?? '', createdAt: DateTime.parse(j['createdAt'] ?? ''));
}

class RedemptionModel {
  final String id, mealType, status;
  final DateTime redeemedDate;
  RedemptionModel({required this.id, required this.mealType, required this.redeemedDate, required this.status});
  factory RedemptionModel.fromJson(Map<String, dynamic> j) => RedemptionModel(
    id: j['_id'] ?? '', mealType: j['mealType'] ?? '', redeemedDate: DateTime.parse(j['redeemedDate'] ?? ''), status: j['status'] ?? '');
}

class RedemptionResponse {
  final String message;
  final RedemptionModel redemption;
  final int remainingTokens;
  RedemptionResponse({required this.message, required this.redemption, required this.remainingTokens});
  factory RedemptionResponse.fromJson(Map<String, dynamic> j) => RedemptionResponse(
    message: j['message'] ?? '', redemption: RedemptionModel.fromJson(j['redemption'] ?? {}), remainingTokens: j['remainingTokens'] ?? 0);
}

class AdminStatsModel {
  final int totalBookings, totalRedemptions, totalStudents, averageWallet;
  AdminStatsModel({required this.totalBookings, required this.totalRedemptions, required this.totalStudents, required this.averageWallet});
  factory AdminStatsModel.fromJson(Map<String, dynamic> j) => AdminStatsModel(
    totalBookings: j['totalBookings'] ?? 0, totalRedemptions: j['totalRedemptions'] ?? 0,
    totalStudents: j['totalStudents'] ?? 0, averageWallet: j['averageWallet'] ?? 0);
}
