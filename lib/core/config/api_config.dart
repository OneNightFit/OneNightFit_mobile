class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const String login = '$baseUrl/api/v1/auth/login/';
  static const String signup = '$baseUrl/api/v1/auth/signup/';
  static const String logout = '$baseUrl/api/v1/auth/logout/';
  static const String profile = '$baseUrl/api/v1/auth/profile/';
  static const String changePassword = '$baseUrl/api/v1/auth/profile/password/';
  static const String rentals = '$baseUrl/api/v1/auth/profile/rentals/';
  static const String shopReport = '$baseUrl/api/v1/auth/profile/shop-report/';

  static const String inspoPosts = '$baseUrl/api/v1/inspo/posts/';
  static const String inspoCreate = '$baseUrl/api/v1/inspo/post/create/';
  static const String inspoProducts = '$baseUrl/api/v1/inspo/products/';
  static const String inspoBookmarks = '$baseUrl/api/v1/inspo/bookmarks/';
  static String inspoPostDetail(int id) => '$baseUrl/api/v1/inspo/posts/$id/';
  static String inspoLike(int id) => '$baseUrl/api/v1/inspo/posts/$id/like/';
  static String inspoBookmark(int id) =>
      '$baseUrl/api/v1/inspo/posts/$id/bookmark/';

  static const String cart = '$baseUrl/api/v1/cart/';
  static const String cartItems = '$baseUrl/api/v1/cart/items/';
  static const String cartSelectStore = '$baseUrl/api/v1/cart/select-store/';
  static const String cartCheckout = '$baseUrl/api/v1/cart/checkout/';
  static const String cartRentals = '$baseUrl/api/v1/cart/rentals/';
  static const String cartRentalReport = '$baseUrl/api/v1/cart/rentals/report/';
  static String cartRentalReturn(int rentalId) => '$baseUrl/api/v1/cart/rentals/$rentalId/return/';
  static String cartItem(String productId) => '$baseUrl/api/v1/cart/items/$productId/';
  static String cartRentalApprove(int rentalId) => '$baseUrl/api/v1/cart/rentals/$rentalId/approve/';
}
