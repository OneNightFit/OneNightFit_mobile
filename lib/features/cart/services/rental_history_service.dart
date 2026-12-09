import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/cart/models/rental_history_model.dart';
import 'package:onenightfit_mobile/features/cart/models/seller_report_model.dart';
import 'package:onenightfit_mobile/features/cart/services/cart_service.dart';

class RentalHistoryService {
  RentalHistoryService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> _headers() {
    final token = AuthService.accessToken;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  /// Riwayat rental sesuai role yang login.
  Future<RentalHistoryResult> fetchRentals() async {
    final response = await _send(
      () => _client.get(Uri.parse(ApiConfig.cartRentals), headers: _headers()),
    );
    final body = _decode(response.body);
    _ensureOk(response, body, 'Failed to load rental history');
    return RentalHistoryResult.fromJson(body);
  }

  /// Menandai rental approved sebagai dikembalikan. Buyer atau seller dari rental tersebut.
  Future<void> returnRental(int rentalId) async {
    final response = await _send(
      () => _client.post(
        Uri.parse(ApiConfig.cartRentalReturn(rentalId)),
        headers: _headers(),
      ),
    );
    _ensureOk(response, _decode(response.body), 'Failed to return the product');
  }

  /// Seller menyetujui rental pending untuk produk miliknya.
  Future<void> approveRental(int rentalId) async {
    final response = await _send(
      () => _client.post(
        Uri.parse(ApiConfig.cartRentalApprove(rentalId)),
        headers: _headers(),
      ),
    );
    _ensureOk(response, _decode(response.body), 'Failed to approve the rental');
  }

  /// Ringkasan toko untuk seller: earnings, jumlah rental, grafik bulanan, dan item terlaris.
  Future<SellerReport> fetchReport() async {
    final response = await _send(
      () => _client.get(
        Uri.parse(ApiConfig.cartRentalReport),
        headers: _headers(),
      ),
    );
    final body = _decode(response.body);
    _ensureOk(response, body, 'Failed to load the shop report');
    final report = body['report'];
    if (report is! Map<String, dynamic>) {
      throw const CartException('The server returned an unexpected response.');
    }
    return SellerReport.fromJson(report);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw const CartException('Unable to connect to the server.');
    } on TimeoutException {
      throw const CartException('The connection to the server timed out.');
    } on http.ClientException {
      throw const CartException('Unable to connect to the server.');
    }
  }

  void _ensureOk(
    http.Response response,
    Map<String, dynamic> body,
    String fallback,
  ) {
    if (response.statusCode == 401) {
      throw const CartException(
        'Your login session has expired. Please log in again.',
      );
    }
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['ok'] != true) {
      throw CartException(
        body['error']?.toString() ?? '$fallback (kode ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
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
