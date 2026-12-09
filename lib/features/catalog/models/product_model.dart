import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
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
    this.imageSource,
    this.reviewCount = 0,
    this.isWishlisted = false,
    this.isOwner = false,
  }) : categoryCode = categoryCode ?? category;

  factory Product.fromJson(Map<String, dynamic> json, {required Uri baseUri}) =>
      _$ProductFromJson(_normalizeProductJson(json, baseUri));

  @JsonKey(includeToJson: false)
  final String id;
  final String name;
  @JsonKey(includeToJson: false)
  final String seller;
  final String description;
  @JsonKey(name: 'category_display', defaultValue: '', includeToJson: false)
  final String category;
  @JsonKey(name: 'category')
  final String categoryCode;
  final String size;
  final double price;
  @JsonKey(name: 'average_rating', defaultValue: 0.0, includeToJson: false)
  final double rating;
  @JsonKey(name: 'rating_count', defaultValue: 0, includeToJson: false)
  final int reviewCount;
  @JsonKey(includeToJson: false)
  final bool isWishlisted;
  @JsonKey(includeToJson: false)
  final bool isOwner;
  @JsonKey(name: 'image', defaultValue: '')
  final String imageUrl;
  @JsonKey(name: 'image_source', includeToJson: false)
  final String? imageSource;

  Map<String, dynamic> toJson() {
    final json = _$ProductToJson(this);
    if (imageSource != null) json['image_source'] = imageSource;
    if (imageSource == 'upload') json.remove('image');
    return json;
  }
}

Map<String, dynamic> _normalizeProductJson(
  Map<String, dynamic> json,
  Uri baseUri,
) {
  final categoryCode = _asString(json['category']);
  final displayCategory = _asString(json['category_display']);
  final image = _firstNonEmpty([
    json['image_file'],
    json['image_src'],
    json['image'],
  ]);
  final imageFile = _asString(json['image_file']).trim();
  final imageUrl = _asString(json['image']).trim();
  final imageSource = imageFile.isNotEmpty
      ? 'upload'
      : imageUrl.isNotEmpty
      ? 'url'
      : null;

  return {
    'id': _asString(json['id']),
    'name': _asString(json['name']),
    'seller': _sellerName(json['seller_display'] ?? json['seller']),
    'description': _asString(json['description']),
    'category_display': displayCategory.isEmpty
        ? categoryLabel(categoryCode)
        : displayCategory,
    'category': categoryCode,
    'size': _asString(json['size']),
    'price': _asDouble(json['price']),
    'average_rating': _asDouble(json['average_rating']),
    'rating_count': _asInt(json['rating_count']),
    'is_wishlisted': json['is_wishlisted'] == true,
    'is_owner': json['is_owner'] == true,
    'image': _resolveImageUrl(image, baseUri),
    'image_source': imageSource,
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
