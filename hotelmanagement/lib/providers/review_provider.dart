import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/admin_models.dart';

class ReviewProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Review> _hotelReviews = [];
  bool _isLoading = false;

  List<Review> get hotelReviews => _hotelReviews;
  bool get isLoading => _isLoading;

  Future<void> fetchHotelReviews(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/reviews/hotel/$hotelId/all');
      _hotelReviews = (response.data as List).map((e) => Review.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitReview({
    required int hotelId,
    required int customerId,
    required int rating,
    required String comment,
  }) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/reviews', data: {
        'hotelId': hotelId,
        'customerId': customerId,
        'rating': rating,
        'comment': comment,
        'status': 'PENDING',
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> replyToReview(int reviewId, String reply) async {
    try {
      // Backend ReviewController.reply reads Map<String,String> key "reply"
      await _dioClient.put('${ApiEndpoints.apiPrefix}/reviews/$reviewId/reply', data: {'reply': reply});
      return true;
    } catch (e) {
      return false;
    }
  }
}
