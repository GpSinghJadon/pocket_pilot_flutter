import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final SharedPreferences _sharedPreferences;
  final FlutterSecureStorage _secureStorage;

  StorageService({
    required SharedPreferences sharedPreferences,
    required FlutterSecureStorage secureStorage,
  })  : _sharedPreferences = sharedPreferences,
        _secureStorage = secureStorage;

  // Secure storage methods (for sensitive data like tokens)
  Future<void> writeSecure(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<String?> readSecure(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<void> deleteSecure(String key) async {
    await _secureStorage.delete(key: key);
  }

  Future<void> clearSecure() async {
    await _secureStorage.deleteAll();
  }

  // Shared preferences methods (for non-sensitive data)
  Future<void> writeString(String key, String value) async {
    await _sharedPreferences.setString(key, value);
  }

  String? readString(String key) {
    return _sharedPreferences.getString(key);
  }

  Future<void> writeInt(String key, int value) async {
    await _sharedPreferences.setInt(key, value);
  }

  int? readInt(String key) {
    return _sharedPreferences.getInt(key);
  }

  Future<void> writeBool(String key, bool value) async {
    await _sharedPreferences.setBool(key, value);
  }

  bool? readBool(String key) {
    return _sharedPreferences.getBool(key);
  }

  Future<void> writeDouble(String key, double value) async {
    await _sharedPreferences.setDouble(key, value);
  }

  double? readDouble(String key) {
    return _sharedPreferences.getDouble(key);
  }

  Future<void> writeStringList(String key, List<String> value) async {
    await _sharedPreferences.setStringList(key, value);
  }

  List<String>? readStringList(String key) {
    return _sharedPreferences.getStringList(key);
  }

  // JSON serialization helpers
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    await writeString(key, jsonString);
  }

  Map<String, dynamic>? readJson(String key) {
    final jsonString = readString(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  Future<void> writeSecureJson(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    await writeSecure(key, jsonString);
  }

  Future<Map<String, dynamic>?> readSecureJson(String key) async {
    final jsonString = await readSecure(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  Future<void> delete(String key) async {
    await _sharedPreferences.remove(key);
  }

  Future<void> clear() async {
    await _sharedPreferences.clear();
  }

  bool containsKey(String key) {
    return _sharedPreferences.containsKey(key);
  }

  Set<String> getKeys() {
    return _sharedPreferences.getKeys();
  }
}