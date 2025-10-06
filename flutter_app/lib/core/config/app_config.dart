class AppConfig {
  static const String baseUrl = 'https://api.pocketpilot.com'; // Replace with your actual API URL
  static const String apiVersion = 'v1';
  static const String fullApiUrl = '$baseUrl/api/$apiVersion';
  
  // API Endpoints
  static const String authEndpoint = '/auth';
  static const String usersEndpoint = '/users';
  static const String expensesEndpoint = '/expenses';
  static const String incomeEndpoint = '/income';
  static const String budgetsEndpoint = '/budgets';
  static const String categoriesEndpoint = '/categories';
  
  // App Settings
  static const String appName = 'PocketPilot';
  static const String defaultCurrency = 'USD';
  static const int defaultPageSize = 10;
  static const int maxPageSize = 100;
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String settingsKey = 'app_settings';
  
  // Validation
  static const int maxDescriptionLength = 500;
  static const int maxNotesLength = 1000;
  static const int maxMerchantLength = 200;
  static const int maxCategoryNameLength = 100;
}