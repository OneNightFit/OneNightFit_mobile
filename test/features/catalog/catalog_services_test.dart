import 'dart:convert' show jsonEncode, latin1;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/features/catalog/services/catalog_services.dart';

void main() {
  test(
    'uploads a selected product image for create and edit requests',
    () async {
      const product = Product(
        id: 'product-id',
        name: 'Linen shirt',
        seller: 'seller',
        description: 'A lightweight shirt',
        category: "Women's Clothing",
        categoryCode: 'women_clothing',
        size: 'M',
        price: 1200,
        rating: 5,
        imageUrl: '',
      );
      final methods = <String>[];
      final service = CatalogService(
        baseUri: Uri.parse('https://api.example/'),
        client: MockClient((request) async {
          expect(request, isA<http.Request>());
          expect(request.method, anyOf('POST', 'PATCH'));
          methods.add(request.method);
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data;'),
          );
          final body = latin1.decode(request.bodyBytes);
          expect(body, contains('name="name"'));
          expect(body, contains(product.name));
          expect(body, contains('name="category"'));
          expect(body, contains(product.categoryCode));
          expect(body, contains('name="image_source"'));
          expect(body, contains('upload'));
          expect(body, contains('name="image_file"; filename="shirt.png"'));
          expect(body, contains('content-type: image/png'));
          expect(body, contains('\x01\x02\x03'));

          return http.Response(
            jsonEncode({
              'id': product.id,
              'name': product.name,
              'seller_display': product.seller,
              'description': product.description,
              'category': product.categoryCode,
              'category_display': product.category,
              'size': product.size,
              'price': product.price,
              'average_rating': product.rating,
              'rating_count': 0,
              'is_wishlisted': false,
              'is_owner': true,
              'image': '',
              'image_file': '/media/catalog/products/shirt.png',
              'image_src': '/media/catalog/products/shirt.png',
            }),
            request.method == 'POST' ? 201 : 200,
          );
        }),
      );
      final image = XFile.fromData(
        Uint8List.fromList([1, 2, 3]),
        path: 'shirt.png',
        name: 'shirt.png',
        mimeType: 'image/png',
      );

      await service.createProduct(product, image: image);
      await service.editProduct(product, image: image);
      expect(methods, ['POST', 'PATCH']);
    },
  );
}
