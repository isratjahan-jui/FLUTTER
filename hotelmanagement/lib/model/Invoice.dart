enum InvoiceStatus { ISSUED, PAID, CANCELLED }
enum InvoiceType { PROFORMA, FINAL }

class Invoice {
  final int id;
  final String invoiceNumber;
  final double amount;
  final InvoiceStatus status;
  final InvoiceType type;
  final DateTime date;
  final int bookingId;
  final int customerId;
  final int hotelId;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.amount,
    required this.status,
    required this.type,
    required this.date,
    required this.bookingId,
    required this.customerId,
    required this.hotelId,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status']),
      type: _parseType(json['type']),
      date: DateTime.parse(json['invoiceDate']),
      bookingId: json['bookingId'],
      customerId: json['customerId'],
      hotelId: json['hotelId'],
    );
  }

  static InvoiceStatus _parseStatus(String? status) {
    switch (status) {
      case 'PAID': return InvoiceStatus.PAID;
      case 'CANCELLED': return InvoiceStatus.CANCELLED;
      case 'ISSUED':
      default: return InvoiceStatus.ISSUED;
    }
  }

  static InvoiceType _parseType(String? type) {
    return type == 'FINAL' ? InvoiceType.FINAL : InvoiceType.PROFORMA;
  }
}
