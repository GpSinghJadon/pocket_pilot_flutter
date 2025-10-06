class AppConstants {
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double buttonRadius = 12.0;
  static const double cardRadius = 16.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Debounce Duration
  static const Duration searchDebounce = Duration(milliseconds: 500);
  
  // Chart Colors
  static const List<String> chartColors = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FECA57',
    '#FF9FF3', '#54A0FF', '#5F27CD', '#00D2D3', '#FF9F43',
    '#FF6348', '#2ED573', '#3742FA', '#F368E0', '#FFA502'
  ];
  
  // Category Icons
  static const Map<String, String> defaultCategoryIcons = {
    'Food': '🍽️',
    'Transportation': '🚗',
    'Housing': '🏠',
    'Utilities': '💡',
    'Healthcare': '🏥',
    'Entertainment': '🎬',
    'Shopping': '🛒',
    'Education': '📚',
    'Travel': '✈️',
    'Investment': '📈',
    'Other': '📝',
  };
  
  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unauthorizedError = 'Unauthorized. Please login again.';
  static const String validationError = 'Please check your input and try again.';
  static const String unknownError = 'An unexpected error occurred.';
}