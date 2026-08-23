import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/hotel_models.dart';

class LocationProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Location> _divisions = [];
  List<Location> _districts = [];
  List<Location> _upazilas = [];
  List<Location> _places = [];
  bool _isLoading = false;

  List<Location> get divisions => _divisions;
  List<Location> get districts => _districts;
  List<Location> get upazilas => _upazilas;
  List<Location> get places => _places;
  bool get isLoading => _isLoading;

  Future<void> fetchDivisions() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/locations/type/DIVISION');
      _divisions = (response.data as List).map((e) => Location.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetching divisions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDistricts(int divisionId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/locations/parent/$divisionId');
      _districts = (response.data as List).map((e) => Location.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetching districts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUpazilas(int districtId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/locations/parent/$districtId');
      _upazilas = (response.data as List).map((e) => Location.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetching upazilas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Hotel>> fetchHotelsByLocation(String type, String name) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/hotels/${type.toLowerCase()}/$name/approved');
      return (response.data as List).map((e) => Hotel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> addLocation(String name, String type, int? parentId) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/locations', data: {
        'name': name,
        'locationType': type,
        'parentId': parentId,
      });
      return true;
    } catch (e) {
      return false;
    }
  }
}
