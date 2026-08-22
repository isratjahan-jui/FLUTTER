import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/food_item_model.dart';
import 'dart:io';

class FoodProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<FoodItem> _hotelMenu = [];
  bool _isLoading = false;
  String? _error;

  List<FoodItem> get hotelMenu => _hotelMenu;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchHotelMenu(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/food-items/hotel/$hotelId');
      _hotelMenu = (response.data as List).map((e) => FoodItem.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load menu';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addFoodItem({
    required String name,
    required double price,
    required String category,
    required int hotelId,
    File? image,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      FormData formData = FormData.fromMap({
        'name': name,
        'price': price,
        'category': category,
        'hotelId': hotelId,
        if (image != null)
          'image': await MultipartFile.fromFile(image.path, filename: 'food.jpg'),
      });

      await _dioClient.postMultipart('${ApiEndpoints.apiPrefix}/food-items', formData);
      await fetchHotelMenu(hotelId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add food item';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteFoodItem(int id, int hotelId) async {
    try {
      await _dioClient.delete('${ApiEndpoints.apiPrefix}/food-items/$id');
      _hotelMenu.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addFoodToBooking(int bookingId, List<int> foodItemIds) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/bookings/$bookingId/food-items', data: foodItemIds);
      return true;
    } catch (e) {
      return false;
    }
  }
}
