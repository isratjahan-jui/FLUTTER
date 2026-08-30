import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/OwnerDashboardStats.dart';
import '../model/Hotel.dart';
import '../model/Booking.dart';

class OwnerService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  OwnerDashboardStats? _stats;
  List<Hotel> _ownerHotels = [];
  List<Booking> _ownerBookings = [];
  bool _isLoading = false;
  String? _error;

  OwnerDashboardStats? get stats => _stats;
  List<Hotel> get ownerHotels => _ownerHotels;
  List<Booking> get ownerBookings => _ownerBookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboardStats(int ownerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get(ApiEndpoints.ownerDashboardStats(ownerId));
      _stats = OwnerDashboardStats.fromJson(response.data);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load dashboard stats';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOwnerHotels(int ownerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get(ApiEndpoints.ownerHotels(ownerId));
      _ownerHotels = (response.data as List).map((e) => Hotel.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load hotels';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOwnerBookings(int ownerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get(ApiEndpoints.ownerBookings(ownerId));
      _ownerBookings = (response.data as List).map((e) => Booking.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load bookings';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateBookingStatus(int bookingId, String status) async {
    try {
      // Backend: PATCH /{id}/status with @RequestParam String status
      await _dioClient.patch('${ApiEndpoints.bookings}/$bookingId/status?status=$status');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addHotel({
    required String name,
    required String address,
    required String city,
    required String description,
    required int ownerId,
    XFile? image,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      FormData formData = FormData.fromMap({
        'name': name,
        'address': address,
        'city': city,
        'description': description,
        'ownerId': ownerId,
        if (image != null)
          'image': kIsWeb
              ? MultipartFile.fromBytes(await image.readAsBytes(), filename: 'hotel.jpg')
              : await MultipartFile.fromFile(image.path, filename: 'hotel.jpg'),
      });

      await _dioClient.postMultipart(ApiEndpoints.hotels, formData);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add hotel';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addRoom({
    required int hotelId,
    required String roomNumber,
    required String type,
    required double price,
    required int capacity,
    XFile? image,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      FormData formData = FormData.fromMap({
        'hotelId': hotelId,
        'roomNumber': roomNumber,
        'roomType': type,
        'price': price,
        'capacity': capacity,
        if (image != null)
          'image': kIsWeb
              ? MultipartFile.fromBytes(await image.readAsBytes(), filename: 'room.jpg')
              : await MultipartFile.fromFile(image.path, filename: 'room.jpg'),
      });

      await _dioClient.postMultipart(ApiEndpoints.rooms, formData);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add room';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateHotel(int id, Map<String, dynamic> data) async {
    try {
      await _dioClient.put('${ApiEndpoints.hotels}/$id', data: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteHotel(int id) async {
    try {
      await _dioClient.delete('${ApiEndpoints.hotels}/$id');
      _ownerHotels.removeWhere((h) => h.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateRoom(int id, Map<String, dynamic> data) async {
    try {
      await _dioClient.put('${ApiEndpoints.rooms}/$id', data: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteRoom(int id) async {
    try {
      await _dioClient.delete('${ApiEndpoints.rooms}/$id');
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleRoomAvailability(int roomId, bool isAvailable) async {
    try {
      final status = isAvailable ? 'AVAILABLE' : 'MAINTENANCE';
      await _dioClient.patch('${ApiEndpoints.rooms}/$roomId/availability', data: status);
      return true;
    } catch (e) {
      return false;
    }
  }
}
