import 'package:flutter/material.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/SupportTicket.dart';
import '../model/SupportReply.dart';

class SupportService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();

  List<SupportTicket> _tickets = [];
  List<SupportReply> _replies = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;

  List<SupportTicket> get tickets => _tickets;
  List<SupportReply> get replies => _replies;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;

  Future<void> fetchCustomerTickets(int customerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/support/customer/$customerId');
      _tickets = (response.data as List).map((e) => SupportTicket.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHotelTickets(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/support/hotel/$hotelId');
      _tickets = (response.data as List).map((e) => SupportTicket.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTicketReplies(int ticketId) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/support-replies/ticket/$ticketId');
      _replies = (response.data as List).map((e) => SupportReply.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching replies: $e');
    }
  }

  Future<bool> createTicket({
    required String subject,
    required String message,
    required String priority,
    required int customerId,
    int? hotelId,
  }) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/support', data: {
        'subject': subject,
        'message': message,
        'priority': priority,
        'customerId': customerId,
        'hotelId': hotelId,
      });
      await fetchCustomerTickets(customerId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> sendReply({
    required int ticketId,
    required String message,
    required int senderId,
    required String senderRole,
  }) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/support-replies', data: {
        'ticketId': ticketId,
        'message': message,
        'senderId': senderId,
        'senderRole': senderRole,
      });
      await fetchTicketReplies(ticketId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateTicketStatus(int ticketId, String status) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/support/$ticketId', data: {'status': status});
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = SupportTicket.fromJson({..._tickets[index].id as Map<String, dynamic>, 'status': status}); // Mocking update
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating ticket status: $e');
    }
  }

  Future<void> assignTicket(int ticketId, int agentId) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/support/$ticketId/assign/$agentId');
      notifyListeners();
    } catch (e) {
      debugPrint('Error assigning ticket: $e');
    }
  }

  Future<void> escalateTicket(int ticketId) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/support/$ticketId/escalate');
      notifyListeners();
    } catch (e) {
      debugPrint('Error escalating ticket: $e');
    }
  }

  Future<void> fetchStats() async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/support/stats');
      _stats = response.data;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching support stats: $e');
    }
  }
}
