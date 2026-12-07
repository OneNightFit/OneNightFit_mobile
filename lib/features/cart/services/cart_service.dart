import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/cart/models/cart_model.dart';

class CartException implements Exception {
  const CartException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CartService {
  CartService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> _headers() {
    final token = AuthService.accessToken;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
    // final token = AuthService.accessToken;
    // if (token == null) {
    //   throw const CartException('Silakan login terlebih dahulu.');
    // }
    // return {
    //   'Content-Type': 'application/json',
    //   'Authorization': 'Token $token',
    // };
  }

  Future<CartSummary> fetchCart() {
    return _request(
      () => _client.get(Uri.parse(ApiConfig.cart), headers: _headers()),
    );
  }

  Future<CartSummary> addItem({required String productId, int days = 1}) {
    return _request(
      () => _client.post(
        Uri.parse(ApiConfig.cartItems),
        headers: _headers(),
        body: jsonEncode({'product_id': productId, 'days': days}),
      ),
    );
  }

  Future<CartSummary> updateItem(String productId, {int? days, bool? selected}) {
    final body = <String, dynamic>{};
    if (days != null) body['days'] = days;
    if (selected != null) body['selected'] = selected;
    return _request(
      () => _client.patch(
        Uri.parse(ApiConfig.cartItem(productId)),
        headers: _headers(),
        body: jsonEncode(body),
      ),
    );
  }

  Future<CartSummary> removeItem(String productId) {
    return _request(
      () => _client.delete(
        Uri.parse(ApiConfig.cartItem(productId)),
        headers: _headers(),
      ),
    );
  }

  Future<CartSummary> selectStore(String store, {required bool selected}) {
    return _request(
      () => _client.post(
        Uri.parse(ApiConfig.cartSelectStore),
        headers: _headers(),
        body: jsonEncode({'store': store, 'selected': selected}),
      ),
    );
  }

  Future<CartSummary> _request(Future<http.Response> Function() send) async {
    final response = await _send(send);
    return _parse(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() send) async {
    try {
      return await send().timeout(_timeout);
    } on SocketException {
      throw const CartException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw const CartException('Koneksi ke server terlalu lama.');
    } on http.ClientException {
      throw const CartException('Tidak dapat terhubung ke server.');
    }
  }

  CartSummary _parse(http.Response response) {
    final body = _decode(response.body);
    final success = response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['ok'] == true;

    if (!success) {
      throw CartException(_errorMessage(response.statusCode, body));
    }

    final cart = body['cart'];
    if (cart is! Map<String, dynamic>) {
      throw const CartException('Respons server tidak sesuai.');
    }
    return CartSummary.fromJson(cart);
  }

  Map<String, dynamic> _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  String _errorMessage(int statusCode, Map<String, dynamic> body) {
    if (statusCode == 401) {
      return 'Sesi login habis, silakan login ulang.';
    }
    if (statusCode == 403) {
      return (body['detail'] ?? 'Akses ke keranjang tidak diizinkan.').toString();
    }

    final error = body['error'] ?? body['detail'];
    if (error != null) {
      return error.toString();
    }

    // Error validasi serializer berbentuk {"field": ["pesan"]}.
    for (final value in body.values) {
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
    }
    return 'Terjadi kesalahan (kode $statusCode).';
  }
}