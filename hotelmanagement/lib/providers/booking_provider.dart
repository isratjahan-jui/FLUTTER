import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/booking_models.dart';

class BookingProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Booking> _customerBookings = [];
  bool _isLoading = false;
  String? _error;
  
  double _discountAmount = 0.0;
  double get discountAmount => _discountAmount;

  void setDiscount(double amount) {
    _discountAmount = amount;
    notifyListeners();
  }

  List<Booking> get customerBookings => _customerBookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCustomerBookings(int customerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dioClient.get(ApiEndpoints.customerBookings(customerId));
      _customerBookings = (response.data as List).map((e) => Booking.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load bookings';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int?> createBooking({
    required int customerId,
    required int hotelId,
    required DateTime checkIn,
    required DateTime checkOut,
    required List<int> roomIds,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // First create the booking
      final bookingResponse = await _dioClient.post(
        ApiEndpoints.bookings,
        data: {
          'customerId': customerId,
          'hotelId': hotelId,
          'checkInDate': checkIn.toIso8601String(),
          'checkOutDate': checkOut.toIso8601String(),
          'status': 'PENDING',
        },
      );

      final int bookingId = bookingResponse.data['id'];

      // Then add rooms to booking
      await _dioClient.post(
        '${ApiEndpoints.apiPrefix}/booking-rooms/multiple',
        data: roomIds.map((id) => {'bookingId': bookingId, 'roomId': id}).toList(),
      );

      _isLoading = false;
      notifyListeners();
      return bookingId;
    } catch (e) {
      _error = 'Booking failed';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<String?> initiatePayment(int bookingId) async {
    try {
      final response = await _dioClient.post(ApiEndpoints.sslInit(bookingId));
      return response.data['gatewayUrl']; // Backend should return the SSLCommerz URL
    } catch (e) {
      return null;
    }
  }

  // Booking Lifecycle Extensions
  Future<bool> onlineCheckin(int bookingId, dynamic formData) async {
    try {
      await _dioClient.postMultipart(ApiEndpoints.onlineCheckin(bookingId), formData);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> expressCheckout(int bookingId) async {
    try {
      await _dioClient.post('${ApiEndpoints.bookings}/$bookingId/express-checkout');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> markNoShow(int bookingId) async {
    try {
      await _dioClient.post('${ApiEndpoints.bookings}/$bookingId/no-show');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addExtraCharges(int bookingId, double amount, String note) async {
    try {
      await _dioClient.patch('${ApiEndpoints.bookings}/$bookingId/extra-charges', data: {'amount': amount, 'note': note});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> cancelBooking(int bookingId) async {
    try {
      await _dioClient.post('${ApiEndpoints.bookings}/$bookingId/cancel');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> rebook(int bookingId, DateTime checkIn, DateTime checkOut) async {
    try {
      await _dioClient.post('${ApiEndpoints.bookings}/$bookingId/rebook', data: {
        'checkInDate': checkIn.toIso8601String(),
        'checkOutDate': checkOut.toIso8601String(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> cancelFoodItem(int bookingId, int foodItemId) async {
    try {
      await _dioClient.put('${ApiEndpoints.bookings}/$bookingId/food-items/cancel', data: {'foodItemId': foodItemId});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> refundPayment(int bookingId) async {
    try {
      await _dioClient.post('${ApiEndpoints.payments}/$bookingId/refund');
      return true;
    } catch (e) {
      return false;
    }
  }
}
