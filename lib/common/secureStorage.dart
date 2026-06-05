import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:repair_man_test/models/user.model.dart';
import 'dart:convert';

class SecureCache {
  static const _storage = FlutterSecureStorage();

  static Future<void> save(String key, String value) async {
    await _storage.write(key: key, value: value);
  }
  static Future<void> saveUserDetails(String key, User user) async {
    await _storage.write(key: key, value: jsonEncode(user));
  }

  static Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  static Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
  }

  static Future<User?> fetchCachedUserDetails() async {
    String? cachedUser = await SecureCache.read('userDetails');

    if (cachedUser == null) {
      return null;
    }

    return User.fromJson(jsonDecode(cachedUser));
  }
}
