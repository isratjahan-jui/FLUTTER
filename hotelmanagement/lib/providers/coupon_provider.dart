import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/coupon_model.dart';

class CouponProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  Coupon? _appliedCoupon;
  bool _isLoading = false;
  String? _error;

  Coupon? get appliedCoupon => _appliedCoupon;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> validateCoupon(String code, int hotelId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/coupons/code/$code/hotel/$hotelId');
      _appliedCoupon = Coupon.fromJson(response.data);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Invalid or expired coupon code';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }
}
