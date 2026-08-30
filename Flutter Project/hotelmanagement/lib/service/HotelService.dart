import 'package:flutter/material.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/Hotel.dart';
import '../model/Room.dart';

class HotelService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  List<Hotel> _hotels = [];
  List<Room> _rooms = [];
  Hotel? _selectedHotel;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<Hotel> get hotels {
    return _hotels.where((h) {
      final matchesSearch = _searchQuery.isEmpty ||
          h.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (h.city?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (h.address?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      final matchesCategory = _selectedCategory == 'All' ||
          h.name.toLowerCase().contains(_selectedCategory.toLowerCase()) ||
          (h.description?.toLowerCase().contains(_selectedCategory.toLowerCase()) ?? false) ||
          (h.city?.toLowerCase().contains(_selectedCategory.toLowerCase()) ?? false);

      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Room> get rooms => _rooms;
  Hotel? get selectedHotel => _selectedHotel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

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
    _searchQuery = query.trim();
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
