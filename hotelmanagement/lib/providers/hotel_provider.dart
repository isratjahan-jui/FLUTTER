import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/hotel_models.dart';
import '../models/room_models.dart';

class HotelProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Hotel> _hotels = [];
  List<Hotel> _filteredHotels = [];
  List<Room> _rooms = [];
  Hotel? _selectedHotel;
  bool _isLoading = false;
  String? _error;

  List<Hotel> get hotels => _filteredHotels.isEmpty ? _hotels : _filteredHotels;
  List<Room> get rooms => _rooms;
  Hotel? get selectedHotel => _selectedHotel;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchApprovedHotels() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dioClient.get(ApiEndpoints.approvedHotels);
      _hotels = (response.data as List).map((e) => Hotel.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load hotels';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHotelDetails(int hotelId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dioClient.get(ApiEndpoints.hotelById(hotelId));
      _selectedHotel = Hotel.fromJson(response.data);
      
      // Fetch rooms for this hotel
      await fetchRoomsByHotel(hotelId);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load hotel details';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRoomsByHotel(int hotelId) async {
    try {
      final response = await _dioClient.get(ApiEndpoints.hotelRooms(hotelId));
      _rooms = (response.data as List).map((e) => Room.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetching rooms: $e');
    }
  }

  void searchHotels(String query) {
    if (query.isEmpty) {
      _filteredHotels = [];
    } else {
      _filteredHotels = _hotels
          .where((h) => h.name.toLowerCase().contains(query.toLowerCase()) || 
                       (h.city?.toLowerCase().contains(query.toLowerCase()) ?? false))
          .toList();
    }
    notifyListeners();
  }
}
