class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';
  static const String inspoPosts = '$baseUrl/api/v1/inspo/posts/';
  static const String inspoCreate = '$baseUrl/api/v1/inspo/post/create/';
  static const String login = '$baseUrl/api/v1/inspo/dev-login/';
  static String inspoPostDetail(int id) => '$baseUrl/api/v1/inspo/posts/$id/';
  static String inspoLike(int id) => '$baseUrl/api/v1/inspo/posts/$id/like/';
  static String inspoBookmark(int id) =>
      '$baseUrl/api/v1/inspo/posts/$id/bookmark/';

  static const String cart = '$baseUrl/api/v1/cart/';
  static const String cartItems = '$baseUrl/api/v1/cart/items/';
  static const String cartSelectStore = '$baseUrl/api/v1/cart/select-store/';
  static const String cartCheckout = '$baseUrl/api/v1/cart/checkout/';
  static String cartItem(String productId) => '$baseUrl/api/v1/cart/items/$productId/';
}