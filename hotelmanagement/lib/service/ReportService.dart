import 'package:flutter/material.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';

class ReportService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  Map<String, dynamic>? _currentReport;
  bool _isLoading = false;

  Map<String, dynamic>? get currentReport => _currentReport;
  bool get isLoading => _isLoading;

  Future<void> fetchHotelReport(int hotelId, String type) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/reports/hotel/$hotelId', queryParameters: {'type': type});
      _currentReport = response.data;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPlatformSummary() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/reports/platform-summary');
      _currentReport = response.data;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }
}
