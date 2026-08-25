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
