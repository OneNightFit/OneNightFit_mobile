import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/catalog/models/product_model.dart';

class CatalogService {
  CatalogService({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUriOverride = baseUri;

  final http.Client _client;
  final Uri? _baseUriOverride;

  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  static Uri get baseUri {
    if (_configuredBaseUrl.isNotEmpty) {
      return Uri.parse(_configuredBaseUrl);
    }

    // Android emulators reach the host machine through 10.0.2.2.
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return Uri.parse('http://$host:8000/');
  }

  Uri get _apiBaseUri => _baseUriOverride ?? baseUri;

  Uri get _productsEndpoint => _apiBaseUri.resolve('/api/v1/catalog/products/');

  Future<List<Product>> fetchProducts() async {
    final response = await _client.get(
      _productsEndpoint,
      headers: _requestHeaders(),
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final List<dynamic> records;
    if (decoded is List) {
      records = decoded;
    } else if (decoded is Map<String, dynamic> && decoded['results'] is List) {
      records = decoded['results'] as List<dynamic>;
    } else if (decoded is Map<String, dynamic> && decoded['data'] is List) {
      records = decoded['data'] as List<dynamic>;
    } else {
      throw const FormatException('Unexpected products response format.');
    }

    return records
        .whereType<Map<String, dynamic>>()
        .map((record) => Product.fromJson(record, baseUri: _apiBaseUri))
        .toList(growable: false);
  }

  /// Creates a product. [headers] must include the session cookie and CSRF
  /// token.
  Future<Product> createProduct(
    Product product, {
    required Map<String, String> headers,
  }) async {
    final response = await _client.post(
      _productsEndpoint,
      headers: _requestHeaders(headers: headers, jsonBody: true),
      body: jsonEncode(product.toJson()),
    );
    _ensureSuccess(response, expectedStatus: 201);
    return _decodeProduct(response);
  }

  /// Updates a product. [headers] must include the session cookie and CSRF
  /// token.
  Future<Product> editProduct(
    Product product, {
    required Map<String, String> headers,
  }) async {
    final endpoint = _productsEndpoint.resolve(
      '${Uri.encodeComponent(product.id)}/',
    );
    final response = await _client.patch(
      endpoint,
      headers: _requestHeaders(headers: headers, jsonBody: true),
      body: jsonEncode(product.toJson()),
    );
    _ensureSuccess(response, expectedStatus: 200);
    return _decodeProduct(response);
  }

  /// Deletes a product. [headers] must include the session cookie and CSRF
  /// token.
  Future<void> deleteProduct(
    String productId, {
    required Map<String, String> headers,
  }) async {
    final endpoint = _productsEndpoint.resolve(
      '${Uri.encodeComponent(productId)}/',
    );
    final response = await _client.delete(
      endpoint,
      headers: _requestHeaders(headers: headers),
    );
    _ensureSuccess(response, expectedStatus: 204);
  }

  Map<String, String> _requestHeaders({
    Map<String, String> headers = const {},
    bool jsonBody = false,
  }) => {
    'Accept': 'application/json',
    if (jsonBody) 'Content-Type': 'application/json; charset=UTF-8',
    ...headers,
  };

  Product _decodeProduct(http.Response response) {
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected product response format.');
    }
    return Product.fromJson(decoded, baseUri: _apiBaseUri);
  }

  void _ensureSuccess(http.Response response, {int? expectedStatus}) {
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        (expectedStatus == null || response.statusCode == expectedStatus)) {
      return;
    }

    final body = utf8.decode(response.bodyBytes).trim();
    throw CatalogApiException(
      body.isEmpty ? 'Catalog API returned HTTP ${response.statusCode}.' : body,
      statusCode: response.statusCode,
    );
  }
}

class CatalogApiException implements Exception {
  const CatalogApiException(this.message, {this.statusCode});

  final int? statusCode;
  final String message;

  @override
  String toString() => statusCode == null
      ? message
      : 'CatalogApiException($statusCode): $message';
}
