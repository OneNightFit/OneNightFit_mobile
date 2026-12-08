import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';

class AuthService {
  static String? accessToken;

  static bool get isLoggedIn => accessToken != null;

  static Future<void> login(String username, String password) async {
    final res = await http.post(
      Uri.parse(ApiConfig.login),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (res.statusCode != 200) {
      String message = 'Login gagal (${res.statusCode})';
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['message'] is String) {
          message = decoded['message'] as String;
        }
      } catch (_) {}
      throw Exception(message);
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    accessToken = data['token'] as String;
  }
}