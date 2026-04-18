import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._secureStore)
      : _dio = Dio(
          BaseOptions(
            baseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api/v1'),
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        );

  final SecureStore _secureStore;
  final Dio _dio;

  bool isBootstrapping = true;
  bool isBusy = false;
  String? token;
  String? role;

  bool get isAuthenticated => token != null && role != null;

  Future<void> bootstrap() async {
    final (storedToken, storedRole) = await _secureStore.readSession();
    token = storedToken;
    role = storedRole;
    isBootstrapping = false;
    notifyListeners();
  }

  Future<String?> login({required String email, required String password}) async {
    isBusy = true;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>('/auth/login', data: {
        'email': email,
        'password': password,
      });

      token = response.data?['token'] as String?;
      role = (response.data?['user'] as Map<String, dynamic>?)?['role'] as String?;

      if (token == null || role == null) {
        return 'Invalid login response.';
      }

      await _secureStore.saveSession(token: token!, role: role!);

      return null;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 || error.response?.statusCode == 422) {
        return 'Invalid credentials.';
      }

      return 'Unable to connect to the API.';
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    token = null;
    role = null;
    await _secureStore.clear();
    notifyListeners();
  }

  Map<String, String> authHeaders() => {
        'Authorization': 'Bearer $token',
      };
}