import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/deal_model.dart';

class DealsProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Deal> _deals = [];
  bool _isLoading = false;
  String? _error;

  List<Deal> get deals => _deals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchGlobalDeals() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/deals');
      _deals = (response.data as List).map((e) => Deal.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load deals';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Deal>> fetchHotelDeals(int hotelId) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/deals/hotel/$hotelId');
      return (response.data as List).map((e) => Deal.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> createDeal(Deal deal) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/deals', data: deal.toRequestJson());
      await _reloadHotel(deal.hotelId);
      return true;
    } catch (e) {
      _error = 'Failed to create deal';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDeal(int id, Deal deal) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/deals/$id', data: deal.toRequestJson());
      await _reloadHotel(deal.hotelId);
      return true;
    } catch (e) {
      _error = 'Failed to update deal';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDeal(int id, int? hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _dioClient.delete('${ApiEndpoints.apiPrefix}/deals/$id');
      await _reloadHotel(hotelId);
      return true;
    } catch (e) {
      _error = 'Failed to delete deal';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _reloadHotel(int? hotelId) async {
    if (hotelId != null) {
      _deals = await fetchHotelDeals(hotelId);
    }
    _isLoading = false;
    notifyListeners();
  }
}
