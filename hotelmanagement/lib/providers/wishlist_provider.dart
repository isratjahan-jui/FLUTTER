import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/wishlist_model.dart';

class WishlistProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Wishlist> _wishlist = [];
  bool _isLoading = false;
  String? _error;

  List<Wishlist> get wishlist => _wishlist;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWishlist(int customerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/wishlists/customer/$customerId');
      _wishlist = (response.data as List).map((e) => Wishlist.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load wishlist';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> checkIfExists(int hotelId) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/wishlists/exists/hotel/$hotelId');
      return response.data == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleWishlist(int hotelId, int customerId) async {
    try {
      final exists = await checkIfExists(hotelId);
      if (exists) {
        // Find wishlist ID and delete
        // In real API, DELETE might take hotelId directly or we find ID first
        await _dioClient.delete('${ApiEndpoints.apiPrefix}/wishlists/hotel/$hotelId');
      } else {
        await _dioClient.post('${ApiEndpoints.apiPrefix}/wishlists', data: {
          'hotelId': hotelId,
          'customerId': customerId,
        });
      }
      await fetchWishlist(customerId);
      return true;
    } catch (e) {
      return false;
    }
  }
}
