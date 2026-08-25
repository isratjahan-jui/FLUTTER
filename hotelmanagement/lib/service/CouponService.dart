import 'package:flutter/material.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/Coupon.dart';

class CouponService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  Coupon? _appliedCoupon;
  List<Coupon> _hotelCoupons = [];
  bool _isLoading = false;
  String? _error;

  Coupon? get appliedCoupon => _appliedCoupon;
  List<Coupon> get hotelCoupons => _hotelCoupons;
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

  Future<List<Coupon>> fetchHotelCoupons(int hotelId) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/coupons/hotel/$hotelId');
      _hotelCoupons = (response.data as List).map((e) => Coupon.fromJson(e)).toList();
      notifyListeners();
      return _hotelCoupons;
    } catch (e) {
      return [];
    }
  }

  Future<bool> createCoupon(Coupon coupon) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/coupons', data: coupon.toRequestJson());
      if (coupon.hotelId != null) await fetchHotelCoupons(coupon.hotelId!);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateCoupon(int id, Coupon coupon) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/coupons/$id', data: coupon.toRequestJson());
      if (coupon.hotelId != null) await fetchHotelCoupons(coupon.hotelId!);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCoupon(int id, int? hotelId) async {
    try {
      await _dioClient.delete('${ApiEndpoints.apiPrefix}/coupons/$id');
      if (hotelId != null) await fetchHotelCoupons(hotelId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deactivateCoupon(int id, int? hotelId) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/coupons/$id/deactivate');
      if (hotelId != null) await fetchHotelCoupons(hotelId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> activateCoupon(int id, int? hotelId) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/coupons/$id/activate');
      if (hotelId != null) await fetchHotelCoupons(hotelId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Manual redemption for walk-in / offline usage.
  /// Note: online bookings increment usedCount server-side automatically
  /// (BookingServiceImple.applyCoupon), so this is only for offline cases.
  Future<bool> redeemCoupon(String code, int hotelId) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/coupons/code/$code/hotel/$hotelId/redeem');
      await fetchHotelCoupons(hotelId);
      return true;
    } catch (e) {
      return false;
    }
  }
}
