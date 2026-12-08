import 'package:onenightfit_mobile/features/inspo/models/onf_product_model.dart';

class InspoPost {
  final int id;
  final String title;
  final String caption;
  final String? price;
  final String imageUrl;
  final String category;
  final String author;
  final String kind;
  final bool isOwner;
  final bool liked;
  final int likeCount;
  final bool saved;
  final List<String> hashtags;
  final List<String> categories;
  final List<OnfProduct> products;

  InspoPost({
    required this.id,
    required this.title,
    required this.caption,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.author,
    required this.kind,
    required this.isOwner,
    required this.liked,
    required this.likeCount,
    required this.saved,
    this.hashtags = const [],
    this.categories = const [],
    this.products = const [],
  });

  factory InspoPost.fromJson(Map<String, dynamic> json) {
    return InspoPost(
      id: json['id'] as int,
      title: (json['title'] ?? '') as String,
      caption: (json['caption'] ?? '') as String,
      price: json['price'] as String?,
      imageUrl: (json['image_url'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      author: (json['author'] ?? '') as String,
      kind: (json['kind'] ?? 'user') as String,
      isOwner: (json['is_owner'] ?? false) as bool,
      liked: (json['liked'] ?? false) as bool,
      likeCount: (json['like_count'] ?? 0) as int,
      saved: (json['saved'] ?? false) as bool,
      hashtags: ((json['hashtags'] ?? []) as List)
          .map((e) => e.toString())
          .toList(),
      categories: ((json['categories'] ?? []) as List)
          .map((e) => e.toString())
          .toList(),
      products: ((json['products'] ?? []) as List)
          .map((e) => OnfProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
