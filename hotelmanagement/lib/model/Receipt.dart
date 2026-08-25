class Receipt {
  final int id;
  final String receiptNumber;
  final double amount;
  final DateTime date;
  final int paymentId;
  final int customerId;

  Receipt({
    required this.id,
    required this.receiptNumber,
    required this.amount,
    required this.date,
    required this.paymentId,
    required this.customerId,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'],
      receiptNumber: json['receiptNumber'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      date: DateTime.parse(json['receiptDate']),
      paymentId: json['paymentId'],
      customerId: json['customerId'],
    );
  }
}
