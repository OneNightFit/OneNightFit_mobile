class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';
  static const String inspoPosts = '$baseUrl/api/v1/inspo/posts/';
  static const String inspoCreate = '$baseUrl/api/v1/inspo/post/create/';
  static const String login = '$baseUrl/api/v1/inspo/dev-login/';
  static String inspoPostDetail(int id) => '$baseUrl/api/v1/inspo/posts/$id/';
}
