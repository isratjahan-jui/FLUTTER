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
