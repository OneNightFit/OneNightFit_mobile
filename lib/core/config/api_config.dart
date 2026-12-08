class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';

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
}
