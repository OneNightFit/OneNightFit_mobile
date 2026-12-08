import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/models/onf_product_model.dart';

class InspoService {
  Future<List<InspoPost>> fetchPosts({String q = ''}) async {
    final uri = Uri.parse(ApiConfig.inspoPosts)
        .replace(queryParameters: q.trim().isEmpty ? null : {'q': q.trim()});
    debugPrint('GET $uri');

    final headers = <String, String>{};
    if (AuthService.isLoggedIn) {
      headers['Authorization'] = 'Token ${AuthService.accessToken}';
    }
    final res = await http.get(uri, headers: headers);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat inspo (${res.statusCode})');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    return data
        .map((e) => InspoPost.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> toggleLike(int id) async {
    final res = await http.post(
      Uri.parse(ApiConfig.inspoLike(id)),
      headers: {'Authorization': 'Token ${AuthService.accessToken}'},
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal like (${res.statusCode})');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<InspoPost>> fetchBookmarks() async {
    final res = await http.get(
      Uri.parse(ApiConfig.inspoBookmarks),
      headers: {'Authorization': 'Token ${AuthService.accessToken}'},
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat bookmark (${res.statusCode})');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    return data
        .map((e) => InspoPost.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<bool> toggleBookmark(int id) async {
    final res = await http.post(
      Uri.parse(ApiConfig.inspoBookmark(id)),
      headers: {'Authorization': 'Token ${AuthService.accessToken}'},
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal simpan (${res.statusCode})');
    }
    return (jsonDecode(res.body) as Map<String, dynamic>)['saved'] as bool;
  }

  Future<InspoPost> fetchPost(int id) async {
    final headers = <String, String>{};
    if (AuthService.isLoggedIn) {
      headers['Authorization'] = 'Token ${AuthService.accessToken}';
    }
    final res = await http.get(
      Uri.parse(ApiConfig.inspoPostDetail(id)),
      headers: headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat detail (${res.statusCode})');
    }
    return InspoPost.fromJson(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
    );
  }

  /// Daftar produk katalog ONF buat tag produk
  Future<List<OnfProduct>> fetchProducts() async {
    final res = await http.get(Uri.parse(ApiConfig.inspoProducts));
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat katalog (${res.statusCode})');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    return data
        .map((e) => OnfProduct.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createPost({
    required String title,
    required String caption,
    required String hashtags,
    required List<String> categories,
    required XFile image,
    List<String> productIds = const [],
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse(ApiConfig.inspoCreate));
    req.headers['Authorization'] = 'Token ${AuthService.accessToken}';
    req.fields['title'] = title;
    req.fields['caption'] = caption;
    req.fields['hashtags'] = hashtags;
    req.fields['kategori'] = categories.join(',');
    req.fields['product_ids'] = productIds.join(',');

    req.files.add(
      http.MultipartFile.fromBytes(
        'image',
        await image.readAsBytes(),
        filename: image.name,
        contentType: MediaType(
          'image',
          image.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg',
        ),
      ),
    );

    final res = await req.send();
    if (res.statusCode != 201) {
      final body = await res.stream.bytesToString();
      final short = body.length > 300 ? body.substring(0, 300) : body;
      throw Exception('Upload gagal (${res.statusCode}): $short');
    }
  }

  Future<void> updatePost({
    required int id,
    required String title,
    required String caption,
    required String hashtags,
    required List<String> categories,
    XFile? image,
    List<String>? productIds,
  }) async {
    final req = http.MultipartRequest(
      'PATCH',
      Uri.parse(ApiConfig.inspoPostDetail(id)),
    );
    req.headers['Authorization'] = 'Token ${AuthService.accessToken}';
    req.fields['title'] = title;
    req.fields['caption'] = caption;
    req.fields['hashtags'] = hashtags;
    req.fields['kategori'] = categories.join(',');
    if (productIds != null) {
      req.fields['product_ids'] = productIds.join(',');
    }

    if (image != null) {
      req.files.add(
        http.MultipartFile.fromBytes(
          'image',
          await image.readAsBytes(),
          filename: image.name,
          contentType: MediaType(
            'image',
            image.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg',
          ),
        ),
      );
    }

    final res = await req.send();
    if (res.statusCode != 200) {
      final body = await res.stream.bytesToString();
      final short = body.length > 300 ? body.substring(0, 300) : body;
      throw Exception('Edit gagal (${res.statusCode}): $short');
    }
  }

  Future<void> deletePost(int id) async {
    final res = await http.delete(
      Uri.parse(ApiConfig.inspoPostDetail(id)),
      headers: {'Authorization': 'Token ${AuthService.accessToken}'},
    );
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Hapus gagal (${res.statusCode})');
    }
  }
}
