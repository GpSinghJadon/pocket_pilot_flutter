import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense.dart';
import '../config/firebase_config.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get _currentUserId => _auth.currentUser?.uid;

  /// Get all expenses for the authenticated user
  Future<List<Expense>> getExpenses({
    int limit = FirebaseConfig.defaultPageSize,
    DateTime? startDate,
    DateTime? endDate,
    String? categoryId,
    DocumentSnapshot? lastDocument,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.expensesCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('expense_date', descending: true);

    if (startDate != null) {
      query = query.where('expense_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('expense_date', isLessThanOrEqualTo: endDate);
    }
    if (categoryId != null) {
      query = query.where('category_id', isEqualTo: categoryId);
    }

    query = query.limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Expense.fromFirestore(doc)).toList();
  }

  /// Get total expenses amount for a date range
  Future<double> getTotalExpenses({
    DateTime? startDate,
    DateTime? endDate,
    String? categoryId,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.expensesCollection)
        .where('user_id', isEqualTo: _currentUserId);

    if (startDate != null) {
      query = query.where('expense_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('expense_date', isLessThanOrEqualTo: endDate);
    }
    if (categoryId != null) {
      query = query.where('category_id', isEqualTo: categoryId);
    }

    final snapshot = await query.get();
    double total = 0.0;
    
    for (final doc in snapshot.docs) {
      final expense = Expense.fromFirestore(doc);
      total += expense.amountAsDouble;
    }
    
    return total;
  }

  /// Get expenses for current month
  Future<List<Expense>> getCurrentMonthExpenses() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return getExpenses(
      startDate: startOfMonth,
      endDate: endOfMonth,
      limit: FirebaseConfig.maxPageSize,
    );
  }

  /// Get total expenses for current month
  Future<double> getCurrentMonthTotalExpenses() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return getTotalExpenses(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );
  }

  /// Create a new expense
  Future<Expense> createExpense(ExpenseCreate expense) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final data = expense.toFirestore()..['user_id'] = _currentUserId!;
      final docRef = await _firestore
          .collection(FirebaseConfig.expensesCollection)
          .add(data);

      final doc = await docRef.get();
      return Expense.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  /// Update an existing expense
  Future<Expense> updateExpense(String id, ExpenseUpdate expense) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.expensesCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Expense not found');
      }

      final existingExpense = Expense.fromFirestore(doc);
      if (existingExpense.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.update(expense.toFirestore());

      final updatedDoc = await docRef.get();
      return Expense.fromFirestore(updatedDoc);
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.expensesCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Expense not found');
      }

      final expense = Expense.fromFirestore(doc);
      if (expense.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.delete();
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  /// Get expense by ID
  Future<Expense> getExpenseById(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final doc = await _firestore
          .collection(FirebaseConfig.expensesCollection)
          .doc(id)
          .get();

      if (!doc.exists) {
        throw Exception('Expense not found');
      }

      final expense = Expense.fromFirestore(doc);
      if (expense.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      return expense;
    } catch (e) {
      throw Exception('Failed to get expense: $e');
    }
  }

  /// Get expenses by category
  Future<List<Expense>> getExpensesByCategory(String categoryId, {
    DateTime? startDate,
    DateTime? endDate,
    int limit = FirebaseConfig.defaultPageSize,
  }) async {
    return getExpenses(
      categoryId: categoryId,
      startDate: startDate,
      endDate: endDate,
      limit: limit,
    );
  }

  /// Get expense statistics
  Future<Map<String, dynamic>> getExpenseStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.expensesCollection)
        .where('user_id', isEqualTo: _currentUserId);

    if (startDate != null) {
      query = query.where('expense_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('expense_date', isLessThanOrEqualTo: endDate);
    }

    final snapshot = await query.get();
    
    if (snapshot.docs.isEmpty) {
      return {
        'total': 0.0,
        'count': 0,
        'average': 0.0,
        'byCategory': <String, double>{},
      };
    }

    double total = 0.0;
    final Map<String, double> byCategory = {};

    for (final doc in snapshot.docs) {
      final expense = Expense.fromFirestore(doc);
      final amount = expense.amountAsDouble;
      total += amount;

      if (byCategory.containsKey(expense.categoryId)) {
        byCategory[expense.categoryId] = byCategory[expense.categoryId]! + amount;
      } else {
        byCategory[expense.categoryId] = amount;
      }
    }

    return {
      'total': total,
      'count': snapshot.docs.length,
      'average': total / snapshot.docs.length,
      'byCategory': byCategory,
    };
  }

  /// Stream of expenses (real-time updates)
  Stream<List<Expense>> getExpensesStream({
    int limit = FirebaseConfig.defaultPageSize,
    DateTime? startDate,
    DateTime? endDate,
    String? categoryId,
  }) {
    if (_currentUserId == null) {
      return Stream.error('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.expensesCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('expense_date', descending: true);

    if (startDate != null) {
      query = query.where('expense_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('expense_date', isLessThanOrEqualTo: endDate);
    }
    if (categoryId != null) {
      query = query.where('category_id', isEqualTo: categoryId);
    }

    query = query.limit(limit);

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Expense.fromFirestore(doc)).toList());
  }
}