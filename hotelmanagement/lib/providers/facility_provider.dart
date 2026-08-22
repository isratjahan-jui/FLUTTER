import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/hotel_models.dart';

class FacilityProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Facility> _hotelFacilities = [];
  bool _isLoading = false;
  String? _error;

  List<Facility> get hotelFacilities => _hotelFacilities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchHotelFacilities(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/facilities/hotel/$hotelId');
      _hotelFacilities = (response.data as List).map((e) => Facility.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load facilities';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bulkSaveFacilities(int hotelId, List<int> facilityIds) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/facilities/bulk/$hotelId', data: facilityIds);
      await fetchHotelFacilities(hotelId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to save facilities';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
