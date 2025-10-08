import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/budget.dart';
import '../config/firebase_config.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get _currentUserId => _auth.currentUser?.uid;

  /// Get all budgets for the authenticated user
  Future<List<Budget>> getBudgets({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.budgetsCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('period_start', descending: true);

    if (startDate != null) {
      query = query.where('period_start', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('period_end', isLessThanOrEqualTo: endDate);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Budget.fromFirestore(doc)).toList();
  }

  /// Get active budgets (current date falls within budget period)
  Future<List<Budget>> getActiveBudgets() async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final now = DateTime.now();
    final snapshot = await _firestore
        .collection(FirebaseConfig.budgetsCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .where('period_start', isLessThanOrEqualTo: now)
        .where('period_end', isGreaterThanOrEqualTo: now)
        .get();

    return snapshot.docs.map((doc) => Budget.fromFirestore(doc)).toList();
  }

  /// Get budget by category
  Future<Budget?> getBudgetByCategory(String categoryId, {
    DateTime? forDate,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final date = forDate ?? DateTime.now();
    final snapshot = await _firestore
        .collection(FirebaseConfig.budgetsCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .where('category_id', isEqualTo: categoryId)
        .where('period_start', isLessThanOrEqualTo: date)
        .where('period_end', isGreaterThanOrEqualTo: date)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Budget.fromFirestore(snapshot.docs.first);
  }

  /// Create a new budget
  Future<Budget> createBudget(BudgetCreate budget) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      // Check for overlapping budgets for the same category
      final existingBudget = await getBudgetByCategory(
        budget.categoryId,
        forDate: budget.periodStart,
      );

      if (existingBudget != null) {
        throw Exception('A budget already exists for this category in the specified period');
      }

      final data = budget.toFirestore()..['user_id'] = _currentUserId!;
      final docRef = await _firestore
          .collection(FirebaseConfig.budgetsCollection)
          .add(data);

      final doc = await docRef.get();
      return Budget.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create budget: $e');
    }
  }

  /// Update an existing budget
  Future<Budget> updateBudget(String id, BudgetUpdate budget) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.budgetsCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Budget not found');
      }

      final existingBudget = Budget.fromFirestore(doc);
      if (existingBudget.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.update(budget.toFirestore());

      final updatedDoc = await docRef.get();
      return Budget.fromFirestore(updatedDoc);
    } catch (e) {
      throw Exception('Failed to update budget: $e');
    }
  }

  /// Delete a budget
  Future<void> deleteBudget(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.budgetsCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Budget not found');
      }

      final budget = Budget.fromFirestore(doc);
      if (budget.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.delete();
    } catch (e) {
      throw Exception('Failed to delete budget: $e');
    }
  }

  /// Get budget by ID
  Future<Budget> getBudgetById(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final doc = await _firestore
          .collection(FirebaseConfig.budgetsCollection)
          .doc(id)
          .get();

      if (!doc.exists) {
        throw Exception('Budget not found');
      }

      final budget = Budget.fromFirestore(doc);
      if (budget.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      return budget;
    } catch (e) {
      throw Exception('Failed to get budget: $e');
    }
  }

  /// Get budget progress (actual spending vs budget)
  Future<Map<String, dynamic>> getBudgetProgress(String budgetId) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final budget = await getBudgetById(budgetId);
      
      // Get total expenses for this category within the budget period
      final expensesSnapshot = await _firestore
          .collection(FirebaseConfig.expensesCollection)
          .where('user_id', isEqualTo: _currentUserId)
          .where('category_id', isEqualTo: budget.categoryId)
          .where('expense_date', isGreaterThanOrEqualTo: budget.periodStart)
          .where('expense_date', isLessThanOrEqualTo: budget.periodEnd)
          .get();

      double totalSpent = 0.0;
      for (final doc in expensesSnapshot.docs) {
        final expenseData = doc.data();
        final amount = double.tryParse(expenseData['amount']?.toString() ?? '0') ?? 0.0;
        totalSpent += amount;
      }

      final budgetAmount = budget.amountAsDouble;
      final remaining = budgetAmount - totalSpent;
      final progressPercentage = budgetAmount > 0 ? (totalSpent / budgetAmount) * 100 : 0.0;

      return {
        'budget_id': budgetId,
        'budget_amount': budgetAmount,
        'total_spent': totalSpent,
        'remaining': remaining,
        'progress_percentage': progressPercentage,
        'is_over_budget': totalSpent > budgetAmount,
        'days_remaining': budget.periodEnd.difference(DateTime.now()).inDays,
        'period_start': budget.periodStart,
        'period_end': budget.periodEnd,
      };
    } catch (e) {
      throw Exception('Failed to get budget progress: $e');
    }
  }

  /// Get all budget progress for active budgets
  Future<List<Map<String, dynamic>>> getAllActiveBudgetProgress() async {
    final activeBudgets = await getActiveBudgets();
    final List<Map<String, dynamic>> progressList = [];

    for (final budget in activeBudgets) {
      if (budget.id != null) {
        final progress = await getBudgetProgress(budget.id!);
        progressList.add(progress);
      }
    }

    return progressList;
  }

  /// Stream of budgets (real-time updates)
  Stream<List<Budget>> getBudgetsStream() {
    if (_currentUserId == null) {
      return Stream.error('User not authenticated');
    }

    return _firestore
        .collection(FirebaseConfig.budgetsCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('period_start', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Budget.fromFirestore(doc)).toList());
  }

  /// Get budget statistics
  Future<Map<String, dynamic>> getBudgetStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.budgetsCollection)
        .where('user_id', isEqualTo: _currentUserId);

    if (startDate != null) {
      query = query.where('period_start', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('period_end', isLessThanOrEqualTo: endDate);
    }

    final snapshot = await query.get();
    
    if (snapshot.docs.isEmpty) {
      return {
        'total_budgets': 0,
        'total_budget_amount': 0.0,
        'active_budgets': 0,
        'over_budget_count': 0,
      };
    }

    double totalBudgetAmount = 0.0;
    int activeBudgets = 0;
    int overBudgetCount = 0;

    for (final doc in snapshot.docs) {
      final budget = Budget.fromFirestore(doc);
      totalBudgetAmount += budget.amountAsDouble;
      
      if (budget.isActive) {
        activeBudgets++;
        
        // Check if over budget
        if (budget.id != null) {
          final progress = await getBudgetProgress(budget.id!);
          if (progress['is_over_budget'] == true) {
            overBudgetCount++;
          }
        }
      }
    }

    return {
      'total_budgets': snapshot.docs.length,
      'total_budget_amount': totalBudgetAmount,
      'active_budgets': activeBudgets,
      'over_budget_count': overBudgetCount,
    };
  }
}