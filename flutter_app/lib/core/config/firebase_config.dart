import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  // Firebase collections
  static const String usersCollection = 'users';
  static const String expensesCollection = 'expenses';
  static const String incomeCollection = 'income';
  static const String budgetsCollection = 'budgets';
  static const String categoriesCollection = 'categories';
  
  // Storage Keys (for local preferences)
  static const String userKey = 'user_data';
  static const String settingsKey = 'app_settings';
  
  // App Settings
  static const String appName = 'PocketPilot';
  static const String defaultCurrency = 'USD';
  static const int defaultPageSize = 10;
  static const int maxPageSize = 100;
  
  // Validation
  static const int maxDescriptionLength = 500;
  static const int maxNotesLength = 1000;
  static const int maxMerchantLength = 200;
  static const int maxCategoryNameLength = 100;

  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }
}