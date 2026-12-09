import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';

class CatalogService {
  CatalogService({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUriOverride = baseUri;

  final http.Client _client;
  final Uri? _baseUriOverride;

  static Uri get baseUri => Uri.parse('${ApiConfig.baseUrl}/');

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

  Future<Product> fetchProduct(String productId) async {
    final endpoint = _productsEndpoint.resolve(
      '${Uri.encodeComponent(productId)}/',
    );
    final response = await _client.get(endpoint, headers: _requestHeaders());
    _ensureSuccess(response);
    return _decodeProduct(response);
  }

  /// Toggles a product in the signed-in user's wishlist.
  Future<bool> toggleWishlist(
    String productId, {
    required bool currentlyWishlisted,
  }) async {
    final endpoint = _productsEndpoint.resolve(
      '${Uri.encodeComponent(productId)}/wishlist/',
    );
    final response = await _client.post(endpoint, headers: _requestHeaders());
    _ensureSuccess(response);

    final body = utf8.decode(response.bodyBytes).trim();
    if (body.isNotEmpty) {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final value = decoded['is_wishlisted'] ?? decoded['wishlisted'];
        if (value is bool) return value;
      }
    }
    return !currentlyWishlisted;
  }

  /// Creates a product using the configured Catalog token authentication.
  Future<Product> createProduct(
    Product product, {
    Map<String, String> headers = const {},
    XFile? image,
  }) async {
    final response = await _sendProduct(
      'POST',
      _productsEndpoint,
      product,
      headers: headers,
      image: image,
    );
    _ensureSuccess(response, expectedStatus: 201);
    return _decodeProduct(response);
  }

  /// Updates a product using the configured Catalog token authentication.
  Future<Product> editProduct(
    Product product, {
    Map<String, String> headers = const {},
    XFile? image,
  }) async {
    final endpoint = _productsEndpoint.resolve(
      '${Uri.encodeComponent(product.id)}/',
    );
    final response = await _sendProduct(
      'PATCH',
      endpoint,
      product,
      headers: headers,
      image: image,
    );
    _ensureSuccess(response, expectedStatus: 200);
    return _decodeProduct(response);
  }

  Future<http.Response> _sendProduct(
    String method,
    Uri endpoint,
    Product product, {
    required Map<String, String> headers,
    XFile? image,
  }) async {
    if (image == null) {
      final request = http.Request(method, endpoint)
        ..headers.addAll(_requestHeaders(headers: headers, jsonBody: true))
        ..body = jsonEncode(product.toJson());
      return http.Response.fromStream(await _client.send(request));
    }

    final request = http.MultipartRequest(method, endpoint)
      ..headers.addAll(_requestHeaders(headers: headers));
    for (final entry in product.toJson().entries) {
      if (entry.key != 'image') {
        request.fields[entry.key] = entry.value.toString();
      }
    }
    request.files.add(
      http.MultipartFile.fromBytes(
        'image_file',
        await image.readAsBytes(),
        filename: image.name,
        contentType: MediaType(
          'image',
          image.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg',
        ),
      ),
    );
    request.fields['image_source'] = 'upload';
    return http.Response.fromStream(await _client.send(request));
  }

  /// Deletes a product using the configured Catalog token authentication.
  Future<void> deleteProduct(
    String productId, {
    Map<String, String> headers = const {},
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

  /// Catalog accepts token authentication before session authentication.
  Map<String, String> get _catalogHeaders => {
    'Accept': 'application/json',
    if (AuthService.accessToken != null)
      'Authorization': 'Token ${AuthService.accessToken}',
  };

  Map<String, String> _requestHeaders({
    Map<String, String> headers = const {},
    bool jsonBody = false,
  }) => {
    ..._catalogHeaders,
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
