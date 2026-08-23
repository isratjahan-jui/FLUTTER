import 'package:flutter/material.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';

class AuditLog {
  final int id;
  final String entityType;
  final int entityId;
  final String action;
  final String performedBy;
  final DateTime timestamp;

  AuditLog({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.performedBy,
    required this.timestamp,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'],
      entityType: json['entityType'] ?? '',
      entityId: json['entityId'] ?? 0,
      action: json['action'] ?? '',
      performedBy: json['performedBy'] ?? 'System',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class AuditProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<AuditLog> _logs = [];
  bool _isLoading = false;

  List<AuditLog> get logs => _logs;
  bool get isLoading => _isLoading;

  Future<void> fetchAuditLogs() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/audit/all');
      _logs = (response.data as List).map((e) => AuditLog.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetching audit logs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
