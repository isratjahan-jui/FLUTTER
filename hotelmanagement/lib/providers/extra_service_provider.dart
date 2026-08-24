import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/extra_service_model.dart';

class ExtraServiceProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<ExtraService> _hotelCatalog = [];
  List<ExtraService> _bookingServices = [];
  bool _isLoading = false;
  String? _error;

  List<ExtraService> get hotelCatalog => _hotelCatalog;
  List<ExtraService> get bookingServices => _bookingServices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchHotelCatalog(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/hotel-extra-services/hotel/$hotelId');
      _hotelCatalog = (response.data as List).map((e) => ExtraService.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load service catalog';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBookingServices(int bookingId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/extra-services/booking/$bookingId');
      _bookingServices = (response.data as List).map((e) => ExtraService.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load booking services';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addServiceToCatalog({
    required String name,
    required double price,
    String? description,
    required int hotelId,
  }) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/hotel-extra-services', data: {
        'name': name,
        'price': price,
        'description': description,
        'hotelId': hotelId,
      });
      await fetchHotelCatalog(hotelId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addServiceToBooking(int bookingId, int serviceCatalogId) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/extra-services', data: {
        'bookingId': bookingId,
        'serviceCatalogId': serviceCatalogId,
        'status': 'PENDING',
      });
      await fetchBookingServices(bookingId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateServiceStatus(int serviceId, String status, int bookingId) async {
    try {
      // Backend: PATCH /{id}/status with @RequestParam String status
      await _dioClient.patch('${ApiEndpoints.apiPrefix}/extra-services/$serviceId/status?status=$status');
      await fetchBookingServices(bookingId);
      return true;
    } catch (e) {
      return false;
    }
  }
}
