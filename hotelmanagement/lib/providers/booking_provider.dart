import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/booking_models.dart';
import '../models/room_models.dart';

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
}
