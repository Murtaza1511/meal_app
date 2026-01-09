/// Centralized storage for all network-related constants including 
/// the base URL, endpoints, and query parameter keys.
class ApiConstants {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  
  // Endpoints
  static const String search = '/search.php';
  static const String lookup = '/lookup.php';
  static const String filter = '/filter.php';
  static const String categories = '/categories.php';
  static const String list = '/list.php';

  // Query Parameters
  static const String querySearch = 's';
  static const String queryLookup = 'i';
  static const String queryCategory = 'c';
  static const String queryArea = 'a';
  static const String listValue = 'list';
}
