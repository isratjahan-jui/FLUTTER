import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../config/SecurityConfig.dart';
import '../model/User.dart';
import '../model/AuthResponse.dart';

class AuthService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();
  final SecurityConfig _storage = SecurityConfig();

  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null;

  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _token = await _storage.getToken();
      final userData = await _storage.getUser();
      if (_token != null && userData != null) {
        _user = User.fromJson(userData);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dioClient.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      final authResponse = AuthResponse.fromJson(response.data);
      _token = authResponse.token;
      _user = authResponse.user;

      await _storage.saveToken(_token!);
      await _storage.saveUser(_user!.toJson());

      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.sendTimeout || e.type == DioExceptionType.receiveTimeout) {
        _error = 'Connection timed out. Check if backend is running and URL is correct.';
      } else if (e.type == DioExceptionType.connectionError) {
        _error = 'Connection error. Check your internet or if the server IP is reachable.';
      } else {
        _error = e.response?.data['message'] ?? 'Login failed: ${e.message}';
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dioClient.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'role': role,
        },
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? 'Registration failed';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    await _storage.clearAll();
    notifyListeners();
  }

  // Auth Extensions
  Future<bool> forgotPassword(String email) async {
    try {
      await _dioClient.post(ApiEndpoints.forgotPassword, data: {'email': email});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> resetPassword(String token, String newPassword) async {
    try {
      await _dioClient.post(ApiEndpoints.resetPassword, data: {'token': token, 'newPassword': newPassword});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    try {
      await _dioClient.post(ApiEndpoints.changePassword, data: {'oldPassword': oldPassword, 'newPassword': newPassword});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> verifyEmail(String token) async {
    try {
      await _dioClient.get(ApiEndpoints.verifyEmail, queryParameters: {'token': token});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateProfile(String name, String phone, XFile? image) async {
    _isLoading = true;
    notifyListeners();
    try {
      FormData formData = FormData.fromMap({
        'name': name,
        'phone': phone,
        if (image != null)
          'image': kIsWeb 
              ? MultipartFile.fromBytes(await image.readAsBytes(), filename: 'profile.jpg')
              : await MultipartFile.fromFile(image.path, filename: 'profile.jpg'),
      });
      
      final response = await _dioClient.postMultipart('${ApiEndpoints.apiPrefix}/users/profile/update', formData);
      _user = User.fromJson(response.data);
      await _storage.saveUser(_user!.toJson());
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
