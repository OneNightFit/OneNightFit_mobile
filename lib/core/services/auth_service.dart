import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';

class AuthService extends ChangeNotifier {
  static String? accessToken;
  static Map<String, dynamic>? currentProfile;

  static bool get isLoggedIn => accessToken != null;
  static String get role => (currentProfile?['role'] ?? 'buyer') as String;
  static bool get isSeller => role == 'seller';
  static bool get isBuyer => role == 'buyer';

  /// Header siap pakai untuk semua request terautentikasi (profile, rentals, shop-report, inspo, dll.)
  static Map<String, String> get authHeaders => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (accessToken != null) 'Authorization': 'Token $accessToken',
      };

  static Future<void> login(String username, String password) async {
    final res = await http.post(
      Uri.parse(ApiConfig.login),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200 || data['status'] == false) {
      throw Exception(data['message'] ?? 'Login gagal (${res.statusCode})');
    }

    accessToken = data['token'] as String;
    if (data['profile'] is Map<String, dynamic>) {
      currentProfile = data['profile'] as Map<String, dynamic>;
    }
  }

  static Future<void> signup({
    required String username,
    required String password,
    String email = '',
    String firstName = '',
    String lastName = '',
    String role = 'buyer',
    String shopName = '',
    String shopDescription = '',
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.signup),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
        'shop_name': shopName,
        'shop_description': shopDescription,
      }),
    );

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 201 || data['status'] == false) {
      throw Exception(data['message'] ?? 'Registrasi gagal (${res.statusCode})');
    }

    accessToken = data['token'] as String;
    if (data['profile'] is Map<String, dynamic>) {
      currentProfile = data['profile'] as Map<String, dynamic>;
    }
  }

  static Future<void> logout() async {
    try {
      if (accessToken != null) {
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: authHeaders,
        );
      }
    } finally {
      accessToken = null;
      currentProfile = null;
    }
  }
}