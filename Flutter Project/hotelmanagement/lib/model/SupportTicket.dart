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
