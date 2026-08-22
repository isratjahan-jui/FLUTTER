enum NotificationType {
  BOOKING_CONFIRMED,
  BOOKING_CANCELLED,
  BOOKING_REMINDER,
  PAYMENT_SUCCESSFUL,
  PAYMENT_FAILED,
  PAYMENT_REFUNDED,
  HOTEL_APPROVED,
  HOTEL_REJECTED,
  REVIEW_RECEIVED,
  SUPPORT_REPLIED,
  GENERAL,
  PROMOTIONAL
}

class AppNotification {
  final int id;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.data,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['title'] ?? 'Notification',
      message: json['message'] ?? '',
      type: _parseType(json['type']),
      isRead: json['read'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      data: json['data'] is String ? null : json['data'],
    );
  }

  static NotificationType _parseType(String? type) {
    return NotificationType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => NotificationType.GENERAL,
    );
  }
}

enum TicketStatus { PENDING, IN_PROGRESS, ESCALATED, RESOLVED, CLOSED }
enum TicketPriority { LOW, MEDIUM, HIGH, URGENT }

class SupportTicket {
  final int id;
  final String subject;
  final String description;
  final TicketStatus status;
  final TicketPriority priority;
  final DateTime createdAt;
  final int customerId;
  final int? agentId;
  final int? hotelId;

  SupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.customerId,
    this.agentId,
    this.hotelId,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'],
      subject: json['subject'] ?? '',
      description: json['message'] ?? json['description'] ?? '',
      status: _parseStatus(json['status']),
      priority: _parsePriority(json['priority']),
      createdAt: DateTime.parse(json['createdAt']),
      customerId: json['customerId'],
      agentId: json['agentId'],
      hotelId: json['hotelId'],
    );
  }

  static TicketStatus _parseStatus(String? status) {
    return TicketStatus.values.firstWhere((e) => e.name == status, orElse: () => TicketStatus.PENDING);
  }

  static TicketPriority _parsePriority(String? priority) {
    return TicketPriority.values.firstWhere((e) => e.name == priority, orElse: () => TicketPriority.LOW);
  }
}

class SupportReply {
  final int id;
  final String message;
  final DateTime createdAt;
  final int senderId;
  final String senderName;
  final String senderRole;

  SupportReply({
    required this.id,
    required this.message,
    required this.createdAt,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
  });

  factory SupportReply.fromJson(Map<String, dynamic> json) {
    return SupportReply(
      id: json['id'],
      message: json['message'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      senderId: json['senderId'],
      senderName: json['senderName'] ?? 'Unknown',
      senderRole: json['senderRole'] ?? 'CUSTOMER',
    );
  }
}
