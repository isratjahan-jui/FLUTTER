import 'package:flutter/material.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/AdminStats.dart';
import '../model/Hotel.dart';
import '../model/User.dart';
import '../model/Review.dart';

class AdminService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  AdminStats? _stats;
  List<Hotel> _pendingHotels = [];
  final List<Hotel> _allHotels = [];
  List<Review> _pendingReviews = [];
  List<User> _allUsers = [];
  bool _isLoading = false;
  String? _error;

  AdminStats? get stats => _stats;
  List<Hotel> get pendingHotels => _pendingHotels;
  List<Hotel> get allHotels => _allHotels;
  List<Review> get pendingReviews => _pendingReviews;
  List<User> get allUsers => _allUsers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchGlobalStats() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/reports/platform-summary');
      _stats = AdminStats.fromJson(response.data);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load platform stats';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingHotels() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get(ApiEndpoints.pendingHotels);
      _pendingHotels = (response.data as List).map((e) => Hotel.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load pending hotels';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> approveHotel(int hotelId) async {
    try {
      await _dioClient.put(ApiEndpoints.approveHotel(hotelId));
      _pendingHotels.removeWhere((h) => h.id == hotelId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error approving hotel: $e');
    }
  }

  Future<void> rejectHotel(int hotelId) async {
    try {
      await _dioClient.put(ApiEndpoints.rejectHotel(hotelId));
      _pendingHotels.removeWhere((h) => h.id == hotelId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error rejecting hotel: $e');
    }
  }

  Future<void> fetchPendingReviews() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/reviews/status/PENDING');
      _pendingReviews = (response.data as List).map((e) => Review.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load reviews';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> moderateReview(int reviewId, bool approve) async {
    try {
      final endpoint = approve 
          ? '${ApiEndpoints.apiPrefix}/reviews/$reviewId/approve'
          : '${ApiEndpoints.apiPrefix}/reviews/$reviewId/reject';
      await _dioClient.put(endpoint);
      _pendingReviews.removeWhere((r) => r.id == reviewId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error moderating review: $e');
    }
  }

  Future<void> fetchAllUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      // Assuming a generic users endpoint or separate ones for customer/owner
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/admins/users/all'); 
      _allUsers = (response.data as List).map((e) => User.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load users';
      _isLoading = false;
      notifyListeners();
    }
  }
}
