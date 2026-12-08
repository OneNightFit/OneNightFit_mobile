import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:onenightfit_mobile/catalog/models/product_model.dart';

class CatalogService {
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

  Future<List<Product>> fetchProducts() async {
    final endpoint = baseUri.resolve('/api/v1/catalog/products/');
    final response = await http.get(
      endpoint,
      headers: const {'Accept': 'application/json'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CatalogApiException(
        'Catalog API returned HTTP ${response.statusCode}.',
      );
    }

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
        .map((record) => Product.fromJson(record, baseUri: baseUri))
        .toList(growable: false);
  }
}

class CatalogApiException implements Exception {
  const CatalogApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
