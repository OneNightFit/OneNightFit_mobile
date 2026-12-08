class OnfProduct {
  final String id;
  final String name;
  final String price;
  final String imageUrl;
  final String description;
  final String category;
  final double rating;
  final int reviewCount;

  const OnfProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.description = '',
    this.category = '',
    this.rating = 0,
    this.reviewCount = 0,
  });

  factory OnfProduct.fromJson(Map<String, dynamic> json) {
    return OnfProduct(
      id: json['id'].toString(),
      name: (json['name'] ?? '').toString(),
      price: (json['price'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
    );
  }
}
