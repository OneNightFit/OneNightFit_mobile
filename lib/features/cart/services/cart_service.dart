import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/cart/models/cart_model.dart';

class CartException implements Exception {
  const CartException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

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
  }

  Future<CartSummary> fetchCart() async {
    final body = await _requestBody(
      () => _client.get(Uri.parse(ApiConfig.cart), headers: _headers()),
    );
    return CartSummary.fromJson(_requireMap(body, 'cart'));
  }

  Future<CartSummary> addItem(
    String productId, {
    required String size,
    int days = 1,
  }) async {
    final body = await _requestBody(
      () => _client.post(
        Uri.parse(ApiConfig.cartItems),
        headers: _headers(),
        body: jsonEncode({'product_id': productId, 'size': size, 'days': days}),
      ),
    );
    return CartSummary.fromJson(_requireMap(body, 'cart'));
  }

  Future<CartSummary> updateItem(
    String productId, {
    int? days,
    bool? selected,
  }) async {
    final payload = <String, dynamic>{};
    if (days != null) payload['days'] = days;
    if (selected != null) payload['selected'] = selected;
    final body = await _requestBody(
      () => _client.patch(
        Uri.parse(ApiConfig.cartItem(productId)),
        headers: _headers(),
        body: jsonEncode(payload),
      ),
    );
    return CartSummary.fromJson(_requireMap(body, 'cart'));
  }

  Future<CartSummary> removeItem(String productId) async {
    final body = await _requestBody(
      () => _client.delete(
        Uri.parse(ApiConfig.cartItem(productId)),
        headers: _headers(),
      ),
    );
    return CartSummary.fromJson(_requireMap(body, 'cart'));
  }

  Future<CartSummary> selectStore(
    String store, {
    required bool selected,
  }) async {
    final body = await _requestBody(
      () => _client.post(
        Uri.parse(ApiConfig.cartSelectStore),
        headers: _headers(),
        body: jsonEncode({'store': store, 'selected': selected}),
      ),
    );
    return CartSummary.fromJson(_requireMap(body, 'cart'));
  }

  /// Data untuk layar checkout: item terpilih, profil, dan opsi yang tersedia.
  Future<CheckoutSummary> fetchCheckout() async {
    final body = await _requestBody(
      () => _client.get(Uri.parse(ApiConfig.cartCheckout), headers: _headers()),
    );
    return CheckoutSummary.fromJson(_requireMap(body, 'checkout'));
  }

  /// Memproses checkout. [shipping] berisi slug toko -> 'pickup' atau 'delivery'.
  Future<CheckoutResult> submitCheckout({
    required Map<String, String> shipping,
    required String payment,
  }) async {
    final body = await _requestBody(
      () => _client.post(
        Uri.parse(ApiConfig.cartCheckout),
        headers: _headers(),
        body: jsonEncode({'shipping': shipping, 'payment': payment}),
      ),
    );
    return CheckoutResult.fromJson(body);
  }

  Future<Map<String, dynamic>> _requestBody(
    Future<http.Response> Function() send,
  ) async {
    final response = await _send(send);
    final body = _decode(response.body);
    final success =
        response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['ok'] == true;

    if (!success) {
      throw CartException(_errorMessage(response.statusCode, body));
    }
    return body;
  }

  Future<http.Response> _send(Future<http.Response> Function() send) async {
    try {
      return await send().timeout(_timeout);
    } on SocketException {
      throw const CartException('Unable to connect to the server.');
    } on TimeoutException {
      throw const CartException('The connection to the server timed out.');
    } on http.ClientException {
      throw const CartException('Unable to connect to the server.');
    }
  }

  Map<String, dynamic> _requireMap(Map<String, dynamic> body, String key) {
    final value = body[key];
    if (value is! Map<String, dynamic>) {
      throw const CartException('The server returned an unexpected response.');
    }
    return value;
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
      return 'Your login session has expired. Please log in again.';
    }
    if (statusCode == 403) {
      return (body['detail'] ?? 'You are not allowed to access this cart.')
          .toString();
    }

    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      return errors.first.toString();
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
    return 'Something went wrong (code $statusCode).';
  }
}
