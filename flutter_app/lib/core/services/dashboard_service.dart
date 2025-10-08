import 'expense_service.dart';
import 'income_service.dart';
import 'budget_service.dart';

class DashboardService {
  final ExpenseService _expenseService;
  final IncomeService _incomeService;
  final BudgetService _budgetService;

  DashboardService(
    this._expenseService,
    this._incomeService,
    this._budgetService,
  );

  /// Get dashboard data for current month
  Future<DashboardData> getCurrentMonthDashboard() async {
    try {
      final totalIncome = await _incomeService.getCurrentMonthTotalIncome();
      final totalExpenses = await _expenseService.getCurrentMonthTotalExpenses();

      return DashboardData(
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        netBalance: totalIncome - totalExpenses,
      );
    } catch (e) {
      // Return default values if calls fail
      return DashboardData(
        totalIncome: 0.0,
        totalExpenses: 0.0,
        netBalance: 0.0,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Get dashboard data for custom date range
  Future<DashboardData> getDashboardData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final totalIncome = await _incomeService.getTotalIncome(
        startDate: startDate,
        endDate: endDate,
      );
      final totalExpenses = await _expenseService.getTotalExpenses(
        startDate: startDate,
        endDate: endDate,
      );

      return DashboardData(
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        netBalance: totalIncome - totalExpenses,
      );
    } catch (e) {
      return DashboardData(
        totalIncome: 0.0,
        totalExpenses: 0.0,
        netBalance: 0.0,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Get enhanced dashboard data with budget information
  Future<EnhancedDashboardData> getEnhancedDashboardData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final totalIncome = await _incomeService.getTotalIncome(
        startDate: startDate,
        endDate: endDate,
      );
      final totalExpenses = await _expenseService.getTotalExpenses(
        startDate: startDate,
        endDate: endDate,
      );
      final expenseStats = await _expenseService.getExpenseStatistics(
        startDate: startDate,
        endDate: endDate,
      );
      final incomeStats = await _incomeService.getIncomeStatistics(
        startDate: startDate,
        endDate: endDate,
      );
      final budgetProgress = await _budgetService.getAllActiveBudgetProgress();

      double totalBudgetAmount = 0.0;
      double totalBudgetSpent = 0.0;
      int overBudgetCount = 0;

      for (final progress in budgetProgress) {
        totalBudgetAmount += progress['budget_amount'] ?? 0.0;
        totalBudgetSpent += progress['total_spent'] ?? 0.0;
        if (progress['is_over_budget'] == true) {
          overBudgetCount++;
        }
      }

      return EnhancedDashboardData(
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        netBalance: totalIncome - totalExpenses,
        expensesByCategory: expenseStats['byCategory'] as Map<String, double>? ?? {},
        expenseCount: expenseStats['count'] ?? 0,
        incomeCount: incomeStats['count'] ?? 0,
        averageExpense: expenseStats['average'] ?? 0.0,
        averageIncome: incomeStats['average'] ?? 0.0,
        totalBudgetAmount: totalBudgetAmount,
        totalBudgetSpent: totalBudgetSpent,
        overBudgetCount: overBudgetCount,
        activeBudgetsCount: budgetProgress.length,
      );
    } catch (e) {
      return EnhancedDashboardData(
        totalIncome: 0.0,
        totalExpenses: 0.0,
        netBalance: 0.0,
        expensesByCategory: {},
        expenseCount: 0,
        incomeCount: 0,
        averageExpense: 0.0,
        averageIncome: 0.0,
        totalBudgetAmount: 0.0,
        totalBudgetSpent: 0.0,
        overBudgetCount: 0,
        activeBudgetsCount: 0,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Get year-to-date dashboard summary
  Future<DashboardData> getYearToDateDashboard() async {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    
    return getDashboardData(
      startDate: startOfYear,
      endDate: now,
    );
  }

  /// Get last 30 days dashboard summary
  Future<DashboardData> getLast30DaysDashboard() async {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    return getDashboardData(
      startDate: thirtyDaysAgo,
      endDate: now,
    );
  }
}

class DashboardData {
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;
  final bool hasError;
  final String? errorMessage;

  DashboardData({
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
    this.hasError = false,
    this.errorMessage,
  });

  bool get hasPositiveBalance => netBalance > 0;
  bool get hasNegativeBalance => netBalance < 0;
  double get savingsRate => totalIncome > 0 ? (netBalance / totalIncome) * 100 : 0;
}

class EnhancedDashboardData extends DashboardData {
  final Map<String, double> expensesByCategory;
  final int expenseCount;
  final int incomeCount;
  final double averageExpense;
  final double averageIncome;
  final double totalBudgetAmount;
  final double totalBudgetSpent;
  final int overBudgetCount;
  final int activeBudgetsCount;

  EnhancedDashboardData({
    required super.totalIncome,
    required super.totalExpenses,
    required super.netBalance,
    required this.expensesByCategory,
    required this.expenseCount,
    required this.incomeCount,
    required this.averageExpense,
    required this.averageIncome,
    required this.totalBudgetAmount,
    required this.totalBudgetSpent,
    required this.overBudgetCount,
    required this.activeBudgetsCount,
    super.hasError = false,
    super.errorMessage,
  });

  double get budgetUtilizationRate => 
      totalBudgetAmount > 0 ? (totalBudgetSpent / totalBudgetAmount) * 100 : 0;
  
  bool get isOverBudgetOverall => totalBudgetSpent > totalBudgetAmount;
  
  double get remainingBudget => totalBudgetAmount - totalBudgetSpent;
}