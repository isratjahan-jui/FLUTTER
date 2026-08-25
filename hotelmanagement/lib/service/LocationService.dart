import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/Location.dart';
import '../model/Hotel.dart';

class LocationService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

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

  Future<bool> addLocation({
    required String name,
    required String city,
    required String type,
    int? parentId,
  }) async {
    try {
      // Backend expects multipart with @RequestPart("data") LocationRequestDTO
      final formData = FormData.fromMap({
        'data': MultipartFile.fromString(
          jsonEncode({
            'locationName': name,
            'city': city,
            'locationType': type,
            if (parentId != null) 'parentId': parentId,
          }),
          contentType: MediaType('application', 'json'),
        ),
      });
      await _dioClient.postMultipart('${ApiEndpoints.apiPrefix}/locations', formData);
      return true;
    } catch (e) {
      return false;
    }
  }
}
