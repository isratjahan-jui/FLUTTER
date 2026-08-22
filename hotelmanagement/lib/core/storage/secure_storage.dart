import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _keyToken = 'jwt_token';
  static const String _keyUser = 'user_data';

  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  Future<void> saveUser(Map<String, dynamic> userData) async {
    await _storage.write(key: _keyUser, value: jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getUser() async {
    String? userStr = await _storage.read(key: _keyUser);
    if (userStr != null) {
      return jsonDecode(userStr);
    }
    return null;
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
