enum PaymentStatus { PENDING, PAID, FAILED, UNPAID, REFUNDED }
enum PaymentType { FULL_ADVANCE, PARTIAL_ADVANCE, CASH_ON_STAY }

class Payment {
  final int id;
  final double amount;
  final PaymentStatus status;
  final PaymentType type;
  final String? transactionId;
  final int bookingId;

  Payment({
    required this.id,
    required this.amount,
    required this.status,
    required this.type,
    this.transactionId,
    required this.bookingId,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status']),
      type: _parseType(json['paymentType']),
      transactionId: json['transactionId'],
      bookingId: json['bookingId'],
    );
  }

  static PaymentStatus _parseStatus(String? status) {
    switch (status) {
      case 'PAID': return PaymentStatus.PAID;
      case 'FAILED': return PaymentStatus.FAILED;
      case 'REFUNDED': return PaymentStatus.REFUNDED;
      case 'UNPAID': return PaymentStatus.UNPAID;
      case 'PENDING':
      default: return PaymentStatus.PENDING;
    }
  }

  static PaymentType _parseType(String? type) {
    switch (type) {
      case 'PARTIAL_ADVANCE': return PaymentType.PARTIAL_ADVANCE;
      case 'CASH_ON_STAY': return PaymentType.CASH_ON_STAY;
      case 'FULL_ADVANCE':
      default: return PaymentType.FULL_ADVANCE;
    }
  }
}
