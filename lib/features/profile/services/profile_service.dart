import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/profile/models/profile_model.dart';
import 'package:onenightfit_mobile/features/profile/models/rental_model.dart';
import 'package:onenightfit_mobile/features/profile/models/shop_report_model.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ProfileService {
  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (AuthService.accessToken != null)
          'Authorization': 'Token ${AuthService.accessToken}',
      };

  static String _extractErrorMessage(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['message'] is String) {
          return decoded['message'] as String;
        }
        if (decoded['detail'] is String) {
          return decoded['detail'] as String;
        }
        if (decoded['errors'] is Map) {
          final errors = decoded['errors'] as Map;
          return errors.values.expand((e) => e is List ? e : [e]).join(', ');
        }
      }
    } catch (_) {}
    return 'Request gagal (${res.statusCode})';
  }

  /// Registrasi akun baru (Buyer atau Seller) sekaligus menyimpan accessToken
  static Future<UserProfile> signup({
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

    if (res.statusCode != 201) {
      throw ApiException(res.statusCode, _extractErrorMessage(res));
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    AuthService.accessToken = data['token'] as String;
    AuthService.currentProfile = data['profile'] as Map<String, dynamic>;
    return UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  /// Logout dari backend (menghapus token di server & di memori aplikasi)
  static Future<void> logout() async {
    try {
      if (AuthService.accessToken != null) {
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: _headers,
        );
      }
    } finally {
      AuthService.accessToken = null;
      AuthService.currentProfile = null;
    }
  }

  /// Mengambil profil pengguna yang sedang login
  static Future<UserProfile> getProfile() async {
    final res = await http.get(
      Uri.parse(ApiConfig.profile),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw ApiException(res.statusCode, _extractErrorMessage(res));
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  /// Memperbarui data profil (biodata, ukuran pakaian, gaya favorit, atau info toko)
  static Future<UserProfile> updateProfile(Map<String, dynamic> payload) async {
    final res = await http.patch(
      Uri.parse(ApiConfig.profile),
      headers: _headers,
      body: jsonEncode(payload),
    );

    if (res.statusCode != 200) {
      throw ApiException(res.statusCode, _extractErrorMessage(res));
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  /// Mengganti password dan memperbarui token aktif
  static Future<void> changePassword({
    required String oldPassword,
    required String newPassword1,
    required String newPassword2,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.changePassword),
      headers: _headers,
      body: jsonEncode({
        'old_password': oldPassword,
        'new_password1': newPassword1,
        'new_password2': newPassword2,
      }),
    );

    if (res.statusCode != 200) {
      throw ApiException(res.statusCode, _extractErrorMessage(res));
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data['token'] is String) {
      AuthService.accessToken = data['token'] as String;
    }
  }

  /// Mengambil daftar riwayat penyewaan (khusus role Buyer)
  static Future<List<RentalRecord>> getRentals() async {
    final res = await http.get(
      Uri.parse(ApiConfig.rentals),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw ApiException(res.statusCode, _extractErrorMessage(res));
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['rentals'] as List<dynamic>? ?? []);
    return list
        .map((item) => RentalRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil ringkasan laporan toko (khusus role Seller)
  static Future<ShopReportResponse> getShopReport() async {
    final res = await http.get(
      Uri.parse(ApiConfig.shopReport),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw ApiException(res.statusCode, _extractErrorMessage(res));
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return ShopReportResponse.fromJson(data);
  }
}