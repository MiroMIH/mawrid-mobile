class ApiEndpoints {
  // Change this to your local IP for physical device testing
  // e.g. http://192.168.1.100:8080/api/v1
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Categories
  static const String categoriesTree = '/categories/tree';
  static const String subscribedCategories = '/seller/categories/subscribed';

  // Feed & Reponses (base path: /seller)
  static const String feed = '/seller/feed';
  static String feedDetail(String id) => '/seller/feed/$id';
  static String reponse(String demandeId) => '/seller/reponses/$demandeId';
  static const String myReponses = '/seller/reponses';
}
