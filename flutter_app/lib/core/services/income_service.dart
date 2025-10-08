import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/income.dart';
import '../config/firebase_config.dart';

class IncomeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get _currentUserId => _auth.currentUser?.uid;

  /// Get all income for the authenticated user
  Future<List<Income>> getIncome({
    int limit = FirebaseConfig.defaultPageSize,
    DateTime? startDate,
    DateTime? endDate,
    DocumentSnapshot? lastDocument,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.incomeCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('income_date', descending: true);

    if (startDate != null) {
      query = query.where('income_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('income_date', isLessThanOrEqualTo: endDate);
    }

    query = query.limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Income.fromFirestore(doc)).toList();
  }

  /// Get total income amount for a date range
  Future<double> getTotalIncome({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.incomeCollection)
        .where('user_id', isEqualTo: _currentUserId);

    if (startDate != null) {
      query = query.where('income_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('income_date', isLessThanOrEqualTo: endDate);
    }

    final snapshot = await query.get();
    double total = 0.0;
    
    for (final doc in snapshot.docs) {
      final income = Income.fromFirestore(doc);
      total += income.amountAsDouble;
    }
    
    return total;
  }

  /// Get income for current month
  Future<List<Income>> getCurrentMonthIncome() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return getIncome(
      startDate: startOfMonth,
      endDate: endOfMonth,
      limit: FirebaseConfig.maxPageSize,
    );
  }

  /// Get total income for current month
  Future<double> getCurrentMonthTotalIncome() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    return getTotalIncome(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );
  }

  /// Create a new income
  Future<Income> createIncome(IncomeCreate income) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final data = income.toFirestore()..['user_id'] = _currentUserId!;
      final docRef = await _firestore
          .collection(FirebaseConfig.incomeCollection)
          .add(data);

      final doc = await docRef.get();
      return Income.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create income: $e');
    }
  }

  /// Update an existing income
  Future<Income> updateIncome(String id, IncomeUpdate income) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.incomeCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Income not found');
      }

      final existingIncome = Income.fromFirestore(doc);
      if (existingIncome.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.update(income.toFirestore());

      final updatedDoc = await docRef.get();
      return Income.fromFirestore(updatedDoc);
    } catch (e) {
      throw Exception('Failed to update income: $e');
    }
  }

  /// Delete an income
  Future<void> deleteIncome(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.incomeCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Income not found');
      }

      final income = Income.fromFirestore(doc);
      if (income.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.delete();
    } catch (e) {
      throw Exception('Failed to delete income: $e');
    }
  }

  /// Get income by ID
  Future<Income> getIncomeById(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final doc = await _firestore
          .collection(FirebaseConfig.incomeCollection)
          .doc(id)
          .get();

      if (!doc.exists) {
        throw Exception('Income not found');
      }

      final income = Income.fromFirestore(doc);
      if (income.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      return income;
    } catch (e) {
      throw Exception('Failed to get income: $e');
    }
  }

  /// Get recurring income
  Future<List<Income>> getRecurringIncome() async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final snapshot = await _firestore
        .collection(FirebaseConfig.incomeCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .where('is_recurring', isEqualTo: true)
        .orderBy('income_date', descending: true)
        .get();

    return snapshot.docs.map((doc) => Income.fromFirestore(doc)).toList();
  }

  /// Get income statistics
  Future<Map<String, dynamic>> getIncomeStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.incomeCollection)
        .where('user_id', isEqualTo: _currentUserId);

    if (startDate != null) {
      query = query.where('income_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('income_date', isLessThanOrEqualTo: endDate);
    }

    final snapshot = await query.get();
    
    if (snapshot.docs.isEmpty) {
      return {
        'total': 0.0,
        'count': 0,
        'average': 0.0,
        'recurring': 0,
        'oneTime': 0,
      };
    }

    double total = 0.0;
    int recurringCount = 0;

    for (final doc in snapshot.docs) {
      final income = Income.fromFirestore(doc);
      total += income.amountAsDouble;
      if (income.isRecurring) recurringCount++;
    }

    return {
      'total': total,
      'count': snapshot.docs.length,
      'average': total / snapshot.docs.length,
      'recurring': recurringCount,
      'oneTime': snapshot.docs.length - recurringCount,
    };
  }

  /// Stream of income (real-time updates)
  Stream<List<Income>> getIncomeStream({
    int limit = FirebaseConfig.defaultPageSize,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    if (_currentUserId == null) {
      return Stream.error('User not authenticated');
    }

    Query query = _firestore
        .collection(FirebaseConfig.incomeCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('income_date', descending: true);

    if (startDate != null) {
      query = query.where('income_date', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('income_date', isLessThanOrEqualTo: endDate);
    }

    query = query.limit(limit);

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Income.fromFirestore(doc)).toList());
  }
}