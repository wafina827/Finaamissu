
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  // Register Customer
  static Future<dynamic> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/register',
      {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    return response;
  }

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/login',
      {
        'email': email,
        'password': password,
      },
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('Format respons login tidak valid');
    }

    final token = response['token'];

    if (token is! String || token.isEmpty) {
      throw Exception('Token login tidak ditemukan');
    }

    // Simpan JWT secara aman
    await _storage.write(
      key: 'auth_token',
      value: token,
    );

    return response;
  }

  // Mengambil JWT
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Logout
  static Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }

  // Memeriksa status login
  static Future<bool> isLoggedIn() async {
    final token = await getToken();

    return token != null && token.isNotEmpty;
  }
}
