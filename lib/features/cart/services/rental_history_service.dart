import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/cart/models/rental_history_model.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';

class RentalHistoryService {
  RentalHistoryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> _headers() {
    final token = AuthService.accessToken;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  /// Riwayat rental sesuai role yang login: buyer melihat pesanannya,
  /// seller melihat rental dari produk miliknya.
  Future<RentalHistoryResult> fetchRentals() async {
    final http.Response response;
    try {
      response = await _client
          .get(Uri.parse(ApiConfig.cartRentals), headers: _headers())
          .timeout(_timeout);
    } on SocketException {
      throw const CartException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw const CartException('Koneksi ke server terlalu lama.');
    } on http.ClientException {
      throw const CartException('Tidak dapat terhubung ke server.');
    }

    if (response.statusCode == 401) {
      throw const CartException('Sesi login habis, silakan login ulang.');
    }

    final body = _decode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300 || body['ok'] != true) {
      throw CartException(
        body['error']?.toString() ??
            'Gagal memuat riwayat rental (kode ${response.statusCode}).',
      );
    }
    return RentalHistoryResult.fromJson(body);
  }

  Map<String, dynamic> _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }
}