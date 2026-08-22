import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/deal_model.dart';

class DealsProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Deal> _deals = [];
  bool _isLoading = false;

  List<Deal> get deals => _deals;
  bool get isLoading => _isLoading;

  Future<void> fetchGlobalDeals() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/deals');
      _deals = (response.data as List).map((e) => Deal.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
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
}
