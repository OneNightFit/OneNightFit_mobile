class Product {
  const Product({
    required this.id,
    required this.name,
    required this.seller,
    required this.description,
    required this.category,
    String? categoryCode,
    required this.size,
    required this.price,
    required this.rating,
    required this.imageUrl,
    this.reviewCount = 0,
    this.isWishlisted = false,
  }) : categoryCode = categoryCode ?? category;

  factory Product.fromJson(Map<String, dynamic> json, {required Uri baseUri}) {
    final categoryCode = _asString(json['category']);
    final displayCategory = _asString(json['category_display']);
    final image = _firstNonEmpty([
      json['image_src'],
      json['image'],
      json['image_file'],
    ]);

    return Product(
      id: _asString(json['id']),
      name: _asString(json['name']),
      seller: _sellerName(json['seller_display'] ?? json['seller']),
      description: _asString(json['description']),
      category: displayCategory.isEmpty
          ? categoryLabel(categoryCode)
          : displayCategory,
      categoryCode: categoryCode,
      size: _asString(json['size_display'] ?? json['size']),
      price: _asDouble(json['price']),
      rating: _asDouble(json['average_rating']),
      reviewCount: _asInt(json['rating_count']),
      isWishlisted: json['is_wishlisted'] == true,
      imageUrl: _resolveImageUrl(image, baseUri),
    );
  }

  final String id;
  final String name;
  final String seller;
  final String description;
  final String category;
  final String categoryCode;
  final String size;
  final double price;
  final double rating;
  final int reviewCount;
  final bool isWishlisted;
  final String imageUrl;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'image': imageUrl,
    'price': price,
    'category': categoryCode,
    'size': size,
  };
}

const productCategories = <String>[
  'All',
  'electronics',
  'jewelery',
  'men_clothing',
  'women_clothing',
];

const productSizes = <String>['S', 'M', 'L', 'XL'];

String categoryLabel(String category) {
  switch (category) {
    case 'electronics':
      return 'Electronics';
    case 'jewelery':
      return 'Jewelry';
    case 'men_clothing':
      return "Men's Clothing";
    case 'women_clothing':
      return "Women's Clothing";
    case 'All':
      return 'All';
    default:
      return category
          .replaceAll('_', ' ')
          .split(' ')
          .map(
            (word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}',
          )
          .join(' ');
  }
}

String _asString(Object? value) {
  if (value == null) return '';
  if (value is Map<String, dynamic>) {
    return _asString(value['name'] ?? value['username'] ?? value['url']);
  }
  return value.toString();
}

String _sellerName(Object? value) => _asString(value);

String _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    final text = _asString(value).trim();
    if (text.isNotEmpty) return text;
  }
  return '';
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return num.tryParse(value?.toString() ?? '')?.round() ?? 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String _resolveImageUrl(String image, Uri baseUri) {
  if (image.isEmpty) return '';
  final uri = Uri.tryParse(image);
  if (uri != null && uri.hasScheme) return uri.toString();
  return baseUri.resolve(image).toString();
}
