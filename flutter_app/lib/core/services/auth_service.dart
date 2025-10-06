import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../models/user.dart';
import '../models/error.dart';
import '../config/app_config.dart';
import 'storage_service.dart';

class AuthService {
  final ApiClient _apiClient;
  final StorageService _storageService;

  AuthService({
    required ApiClient apiClient,
    required StorageService storageService,
  })  : _apiClient = apiClient,
        _storageService = storageService;

  User? _currentUser;
  String? _currentToken;

  User? get currentUser => _currentUser;
  String? get currentToken => _currentToken;
  bool get isAuthenticated => _currentToken != null;

  Future<void> initialize() async {
    // Load saved token and user data
    _currentToken = await _storageService.readSecure(AppConfig.tokenKey);
    if (_currentToken != null) {
      _apiClient.setToken(_currentToken);
      
      // Load user data
      final userData = await _storageService.readSecureJson(AppConfig.userKey);
      if (userData != null) {
        try {
          _currentUser = User.fromJson(userData);
        } catch (e) {
          // If user data is corrupted, clear it
          await logout();
        }
      }
    }
  }

  Future<User> register(UserCreate userCreate) async {
    try {
      final response = await _apiClient.post(
        '${AppConfig.authEndpoint}/register',
        data: userCreate.toJson(),
      );

      if (response.data != null) {
        final user = User.fromJson(response.data);
        return user;
      } else {
        throw ServerException('Registration failed: No data received');
      }
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw AppException('Registration failed: ${e.toString()}');
    }
  }

  Future<User> login(String username, String password) async {
    try {
      final response = await _apiClient.post(
        '${AppConfig.authEndpoint}/login',
        data: {
          'username': username,
          'password': password,
          'grant_type': 'password',
        },
        options: Options(
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      if (response.data != null) {
        final token = Token.fromJson(response.data);
        _currentToken = token.accessToken;
        _apiClient.setToken(_currentToken);

        // Save token securely
        await _storageService.writeSecure(AppConfig.tokenKey, _currentToken!);

        // Get user profile
        final userProfile = await getCurrentUserProfile();
        return userProfile;
      } else {
        throw ServerException('Login failed: No data received');
      }
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw AppException('Login failed: ${e.toString()}');
    }
  }

  Future<User> getCurrentUserProfile() async {
    try {
      final response = await _apiClient.get('${AppConfig.usersEndpoint}/me');

      if (response.data != null) {
        _currentUser = User.fromJson(response.data);
        
        // Save user data securely
        await _storageService.writeSecureJson(
          AppConfig.userKey,
          _currentUser!.toJson(),
        );

        return _currentUser!;
      } else {
        throw ServerException('Failed to get user profile: No data received');
      }
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw AppException('Failed to get user profile: ${e.toString()}');
    }
  }

  Future<User> updateProfile(UserUpdate userUpdate) async {
    try {
      final response = await _apiClient.put(
        '${AppConfig.usersEndpoint}/me',
        data: userUpdate.toJson(),
      );

      if (response.data != null) {
        _currentUser = User.fromJson(response.data);
        
        // Update saved user data
        await _storageService.writeSecureJson(
          AppConfig.userKey,
          _currentUser!.toJson(),
        );

        return _currentUser!;
      } else {
        throw ServerException('Profile update failed: No data received');
      }
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw AppException('Profile update failed: ${e.toString()}');
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final passwordChange = PasswordChange(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await _apiClient.put(
        '${AppConfig.usersEndpoint}/me/password',
        data: passwordChange.toJson(),
      );
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw AppException('Password change failed: ${e.toString()}');
    }
  }

  Future<void> deactivateAccount() async {
    try {
      await _apiClient.delete('${AppConfig.usersEndpoint}/me');
      await logout();
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw AppException('Account deactivation failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _currentToken = null;
    _apiClient.clearToken();

    // Clear stored data
    await _storageService.deleteSecure(AppConfig.tokenKey);
    await _storageService.deleteSecure(AppConfig.userKey);
  }

  Future<void> clearAllData() async {
    await logout();
    await _storageService.clearSecure();
    await _storageService.clear();
  }
}