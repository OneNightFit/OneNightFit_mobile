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
    );
  }
}