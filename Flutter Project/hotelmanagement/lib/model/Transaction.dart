enum TransactionType { CREDIT, DEBIT }

class Transaction {
  final int id;
  final double amount;
  final TransactionType type;
  final String? note;
  final DateTime date;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    this.note,
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      type: json['transactionType'] == 'DEBIT' ? TransactionType.DEBIT : TransactionType.CREDIT,
      note: json['note'],
      date: DateTime.parse(json['transactionDate']),
    );
  }
}
