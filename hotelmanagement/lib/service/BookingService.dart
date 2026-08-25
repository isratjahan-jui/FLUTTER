import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/Booking.dart';
import '../model/BookingRoom.dart';
import '../model/Hotel.dart';
import '../model/Room.dart';

class BookingService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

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
    required int roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    int numberOfRooms = 1,
    int totalGuests = 1,
    String? couponCode,
    double? discountRate,
    double? dealDiscountAmount,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Backend BookingRequestDTO expects yyyy-MM-dd (@JsonFormat) — not ISO8601
      final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

      final bookingResponse = await _dioClient.post(
        ApiEndpoints.bookings,
        data: {
          'customerId': customerId,
          'hotelId': hotelId,
          'roomId': roomId,
          'checkInDate': dateFormat.format(checkIn),
          'checkOutDate': dateFormat.format(checkOut),
          'numberOfRooms': numberOfRooms,
          'totalGuests': totalGuests,
          'advanceAmount': 0,
          if (couponCode != null && couponCode.isNotEmpty) 'couponCode': couponCode,
          if (discountRate != null) 'discountRate': discountRate,
          if (dealDiscountAmount != null) 'dealDiscountAmount': dealDiscountAmount,
        },
      );

      final int bookingId = bookingResponse.data['id'];

      // Keep the booking-room join rows in sync with the room attached above
      await _dioClient.post(
        '${ApiEndpoints.apiPrefix}/booking-rooms/multiple',
        data: [
          {'bookingId': bookingId, 'roomId': roomId},
        ],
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
      // Backend: PATCH /{id}/extra-charges with @RequestParam double amount
      // + optional @RequestParam note (persisted to bookings.extra_charge_note)
      final uri = Uri(
        path: '${ApiEndpoints.bookings}/$bookingId/extra-charges',
        queryParameters: {
          'amount': amount.toString(),
          if (note.trim().isNotEmpty) 'note': note.trim(),
        },
      );
      await _dioClient.patch(uri.toString());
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

  Future<bool> rebook({
    required int bookingId,
    required int customerId,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    try {
      // Backend rebook expects a FULL BookingRequestDTO (@NotNull customerId/
      // hotelId/roomId), so fetch the original booking first and rebuild it.
      final details = await _dioClient.get('${ApiEndpoints.apiPrefix}/bookings/$bookingId');
      final data = details.data as Map<String, dynamic>;
      final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

      await _dioClient.post('${ApiEndpoints.bookings}/$bookingId/rebook', data: {
        'customerId': customerId,
        'hotelId': data['hotelId'],
        'roomId': data['roomId'],
        'checkInDate': dateFormat.format(checkIn),
        'checkOutDate': dateFormat.format(checkOut),
        'numberOfRooms': (data['numberOfRooms'] as num?)?.toInt() ?? 1,
        'totalGuests': (data['totalGuests'] as num?)?.toInt() ?? 1,
        'advanceAmount': 0,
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
