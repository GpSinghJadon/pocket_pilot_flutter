class AppConfig {
  static const String baseUrl = 'http://127.0.0.1:8000'; // Replace with your actual API URL
  static const String apiVersion = 'v1';
  static const String fullApiUrl = '$baseUrl/api/$apiVersion';

  // API Endpoints
  static const String authEndpoint = '/auth';
  static const String usersEndpoint = '/users';
  static const String expensesEndpoint = '/expenses';
  static const String incomeEndpoint = '/income';
  static const String budgetsEndpoint = '/budgets';
  static const String categoriesEndpoint = '/categories';

  // Extended Endpoints for refactor
  static const String overviewEndpoint = '/overview';
  static const String transactionsRecentEndpoint = '/transactions/recent';
  static const String budgetsAlertsEndpoint = '/budgets/alerts';
  static const String budgetsAnalyticsEndpoint = '/budgets/analytics';
  static const String userMeEndpoint = '/users/me';
  static const String userPreferencesEndpoint = '/users/preferences';
  static const String userSecurityEndpoint = '/users/security';
  static const String supportEndpoint = '/support';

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