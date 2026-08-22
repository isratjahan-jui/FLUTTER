import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/financial_models.dart';

class ReceiptProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Receipt> _receipts = [];
  bool _isLoading = false;

  List<Receipt> get receipts => _receipts;
  bool get isLoading => _isLoading;

  Future<void> fetchHotelReceipts(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/receipts/hotel/$hotelId');
      _receipts = (response.data as List).map((e) => Receipt.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Receipt?> generateReceipt(int paymentId) async {
    try {
      final response = await _dioClient.post('${ApiEndpoints.apiPrefix}/receipts/generate/$paymentId');
      return Receipt.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }
}
