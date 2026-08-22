import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/financial_models.dart';

class CommissionProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Commission> _ownerCommissions = [];
  double _totalCommission = 0.0;
  bool _isLoading = false;

  List<Commission> get ownerCommissions => _ownerCommissions;
  double get totalCommission => _totalCommission;
  bool get isLoading => _isLoading;

  Future<void> fetchOwnerCommissions(int ownerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/commissions/owner/$ownerId');
      _ownerCommissions = (response.data as List).map((e) => Commission.fromJson(e)).toList();
      
      final totalResponse = await _dioClient.get('${ApiEndpoints.apiPrefix}/commissions/owner/$ownerId/total');
      _totalCommission = (totalResponse.data as num).toDouble();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAdminTotalCommission() async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/commissions/admin/total');
      _totalCommission = (response.data as num).toDouble();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching total commission: $e');
    }
  }
}
