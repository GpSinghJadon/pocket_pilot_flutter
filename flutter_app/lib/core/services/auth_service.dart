import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as app_user;
import '../config/firebase_config.dart';
import 'storage_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storageService;

  AuthService({
    required StorageService storageService,
  }) : _storageService = storageService;

  app_user.User? _currentUser;
  
  app_user.User? get currentUser => _currentUser;
  bool get isAuthenticated => _auth.currentUser != null;
  String? get currentUserId => _auth.currentUser?.uid;

  Future<void> initialize() async {
    // Listen to auth state changes
    _auth.authStateChanges().listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        await _loadUserProfile(firebaseUser.uid);
      } else {
        _currentUser = null;
        await _storageService.deleteSecure(FirebaseConfig.userKey);
      }
    });

    // Load current user if already authenticated
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      await _loadUserProfile(firebaseUser.uid);
    }
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection(FirebaseConfig.usersCollection).doc(uid).get();
      if (doc.exists) {
        _currentUser = app_user.User.fromFirestore(doc);
        await _storageService.writeSecureJson(FirebaseConfig.userKey, _currentUser!.toJson());
      }
    } catch (e) {
      print('Error loading user profile: $e');
    }
  }

  Future<app_user.User> register(app_user.UserCreate userCreate) async {
    try {
      // Create user with Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: userCreate.email,
        password: userCreate.password,
      );

      if (credential.user == null) {
        throw Exception('Failed to create user');
      }

      // Create user profile in Firestore
      final userData = userCreate.toFirestore()..['user_id'] = credential.user!.uid;
      await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(credential.user!.uid)
          .set(userData);

      // Load the user profile
      await _loadUserProfile(credential.user!.uid);

      return _currentUser!;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<app_user.User> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Failed to sign in');
      }

      // Load the user profile
      await _loadUserProfile(credential.user!.uid);

      return _currentUser!;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      _currentUser = null;
      await _storageService.deleteSecure(FirebaseConfig.userKey);
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  Future<app_user.User> updateProfile(app_user.UserUpdate userUpdate) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }

    try {
      // Update user profile in Firestore
      await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(user.uid)
          .update(userUpdate.toFirestore());

      // Reload the user profile
      await _loadUserProfile(user.uid);

      return _currentUser!;
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }

    try {
      // Reauthenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Password change failed: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user');
    }

    try {
      // Delete user data from Firestore
      await _firestore.collection(FirebaseConfig.usersCollection).doc(user.uid).delete();
      
      // Delete all user's expenses
      final expensesQuery = await _firestore
          .collection(FirebaseConfig.expensesCollection)
          .where('user_id', isEqualTo: user.uid)
          .get();
      
      final batch = _firestore.batch();
      for (final doc in expensesQuery.docs) {
        batch.delete(doc.reference);
      }

      // Delete all user's income
      final incomeQuery = await _firestore
          .collection(FirebaseConfig.incomeCollection)
          .where('user_id', isEqualTo: user.uid)
          .get();
      
      for (final doc in incomeQuery.docs) {
        batch.delete(doc.reference);
      }

      // Delete all user's budgets
      final budgetsQuery = await _firestore
          .collection(FirebaseConfig.budgetsCollection)
          .where('user_id', isEqualTo: user.uid)
          .get();
      
      for (final doc in budgetsQuery.docs) {
        batch.delete(doc.reference);
      }

      // Delete all user's categories
      final categoriesQuery = await _firestore
          .collection(FirebaseConfig.categoriesCollection)
          .where('user_id', isEqualTo: user.uid)
          .get();
      
      for (final doc in categoriesQuery.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      // Delete Firebase Auth user
      await user.delete();
      
      _currentUser = null;
      await _storageService.deleteSecure(FirebaseConfig.userKey);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Account deletion failed: $e');
    }
  }

  Exception _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return Exception('The password provided is too weak.');
      case 'email-already-in-use':
        return Exception('The account already exists for that email.');
      case 'user-not-found':
        return Exception('No user found for that email.');
      case 'wrong-password':
        return Exception('Wrong password provided.');
      case 'invalid-email':
        return Exception('The email address is not valid.');
      case 'user-disabled':
        return Exception('This user account has been disabled.');
      case 'too-many-requests':
        return Exception('Too many requests. Please try again later.');
      case 'requires-recent-login':
        return Exception('This operation requires recent authentication. Please log in again.');
      default:
        return Exception('Authentication error: ${e.message}');
    }
  }
}