import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../services/expense_service.dart';
import '../services/income_service.dart';
import '../services/dashboard_service.dart';
import '../services/budget_service.dart';
import '../services/category_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  // Core services
  getIt.registerSingleton<StorageService>(
    StorageService(
      sharedPreferences: getIt<SharedPreferences>(),
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );
  getIt.registerSingleton<AuthService>(
    AuthService(
      storageService: getIt<StorageService>(),
    ),
  );

  // Data services
  getIt.registerSingleton<ExpenseService>(ExpenseService());
  getIt.registerSingleton<IncomeService>(IncomeService());
  getIt.registerSingleton<BudgetService>(BudgetService());
  getIt.registerSingleton<CategoryService>(CategoryService());
  getIt.registerSingleton<DashboardService>(
    DashboardService(
      getIt<ExpenseService>(),
      getIt<IncomeService>(),
      getIt<BudgetService>(),
    ),
  );

  // TODO: Register repositories
  // TODO: Register BLoCs
}