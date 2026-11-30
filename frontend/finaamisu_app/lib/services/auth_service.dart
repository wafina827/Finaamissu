
import 'dart:convert';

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
    final user = response['user'];

    if (token is! String || token.isEmpty) {
      throw Exception('Token login tidak ditemukan');
    }

    if (user is! Map<String, dynamic>) {
      throw Exception('Data pengguna tidak ditemukan');
    }

    final role = user['role'];

    if (role != 'admin' && role != 'customer') {
      throw Exception('Role pengguna tidak valid');
    }

    await _storage.write(
      key: 'auth_token',
      value: token,
    );

    await _storage.write(
      key: 'auth_user',
      value: jsonEncode(user),
    );

    return response;
  }

  // Mengambil JWT
  static Future<String?> getToken() async {
    return _storage.read(key: 'auth_token');
  }

  // Mengambil data pengguna
  static Future<Map<String, dynamic>?> getUser() async {
    final userData = await _storage.read(key: 'auth_user');

    if (userData == null || userData.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(userData);

    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    return decoded;
  }

  // Mengambil role pengguna
  static Future<String?> getUserRole() async {
    final user = await getUser();
    return user?['role']?.toString();
  }

  // Logout
  static Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'auth_user');
  }

  // Memeriksa status login
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
