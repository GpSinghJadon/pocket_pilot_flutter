import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/category.dart';
import '../config/firebase_config.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get _currentUserId => _auth.currentUser?.uid;

  /// Get all categories for the authenticated user
  Future<List<Category>> getCategories() async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final snapshot = await _firestore
        .collection(FirebaseConfig.categoriesCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('name')
        .get();

    return snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList();
  }

  /// Create a new category
  Future<Category> createCategory(CategoryCreate category) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final data = category.toFirestore()..['user_id'] = _currentUserId!;
      final docRef = await _firestore
          .collection(FirebaseConfig.categoriesCollection)
          .add(data);

      final doc = await docRef.get();
      return Category.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create category: $e');
    }
  }

  /// Update an existing category
  Future<Category> updateCategory(String id, CategoryUpdate category) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.categoriesCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Category not found');
      }

      final existingCategory = Category.fromFirestore(doc);
      if (existingCategory.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      await docRef.update(category.toFirestore());

      final updatedDoc = await docRef.get();
      return Category.fromFirestore(updatedDoc);
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  /// Delete a category
  Future<void> deleteCategory(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final docRef = _firestore
          .collection(FirebaseConfig.categoriesCollection)
          .doc(id);

      // Verify ownership
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Category not found');
      }

      final category = Category.fromFirestore(doc);
      if (category.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      // Check if category is being used in expenses or budgets
      final expenseCheck = await _firestore
          .collection(FirebaseConfig.expensesCollection)
          .where('user_id', isEqualTo: _currentUserId)
          .where('category_id', isEqualTo: id)
          .limit(1)
          .get();

      if (expenseCheck.docs.isNotEmpty) {
        throw Exception('Cannot delete category that is being used in expenses');
      }

      final budgetCheck = await _firestore
          .collection(FirebaseConfig.budgetsCollection)
          .where('user_id', isEqualTo: _currentUserId)
          .where('category_id', isEqualTo: id)
          .limit(1)
          .get();

      if (budgetCheck.docs.isNotEmpty) {
        throw Exception('Cannot delete category that is being used in budgets');
      }

      await docRef.delete();
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  /// Get category by ID
  Future<Category> getCategoryById(String id) async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    try {
      final doc = await _firestore
          .collection(FirebaseConfig.categoriesCollection)
          .doc(id)
          .get();

      if (!doc.exists) {
        throw Exception('Category not found');
      }

      final category = Category.fromFirestore(doc);
      if (category.userId != _currentUserId) {
        throw Exception('Unauthorized');
      }

      return category;
    } catch (e) {
      throw Exception('Failed to get category: $e');
    }
  }

  /// Stream of categories (real-time updates)
  Stream<List<Category>> getCategoriesStream() {
    if (_currentUserId == null) {
      return Stream.error('User not authenticated');
    }

    return _firestore
        .collection(FirebaseConfig.categoriesCollection)
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList());
  }

  /// Create default categories for new users
  Future<void> createDefaultCategories() async {
    if (_currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final defaultCategories = [
      {'name': 'Food & Dining', 'icon': '🍽️', 'color': '#FF6B6B'},
      {'name': 'Transportation', 'icon': '🚗', 'color': '#4ECDC4'},
      {'name': 'Shopping', 'icon': '🛍️', 'color': '#45B7D1'},
      {'name': 'Entertainment', 'icon': '🎬', 'color': '#FFA07A'},
      {'name': 'Bills & Utilities', 'icon': '💡', 'color': '#98D8C8'},
      {'name': 'Healthcare', 'icon': '🏥', 'color': '#F7DC6F'},
      {'name': 'Education', 'icon': '📚', 'color': '#BB8FCE'},
      {'name': 'Travel', 'icon': '✈️', 'color': '#85C1E9'},
      {'name': 'Groceries', 'icon': '🛒', 'color': '#82E0AA'},
      {'name': 'Personal Care', 'icon': '💄', 'color': '#F8BBD0'},
    ];

    final batch = _firestore.batch();
    final now = DateTime.now();

    for (final categoryData in defaultCategories) {
      final docRef = _firestore.collection(FirebaseConfig.categoriesCollection).doc();
      batch.set(docRef, {
        'user_id': _currentUserId,
        'name': categoryData['name'],
        'icon': categoryData['icon'],
        'color': categoryData['color'],
        'description': 'Default category',
        'created_at': now,
        'updated_at': now,
      });
    }

    await batch.commit();
  }
}