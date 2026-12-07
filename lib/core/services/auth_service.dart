import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';

class AuthService {
  static String? accessToken;

  static bool get isLoggedIn => accessToken != null;
  static Future<void> login(String username, String password) async {
    final res = await http.post(
      Uri.parse(ApiConfig.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (res.statusCode != 200) {
      throw Exception('Login gagal (${res.statusCode})');
    }
    accessToken = jsonDecode(res.body)['token'] as String;
  }
}
