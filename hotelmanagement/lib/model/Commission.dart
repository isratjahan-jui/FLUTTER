class Commission {
  final int id;
  final double amount;
  final double rate;
  final DateTime date;
  final int bookingId;

  Commission({
    required this.id,
    required this.amount,
    required this.rate,
    required this.date,
    required this.bookingId,
  });

  factory Commission.fromJson(Map<String, dynamic> json) {
    return Commission(
      id: json['id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      rate: (json['commissionRate'] ?? 0.0).toDouble(),
      date: DateTime.parse(json['commissionDate']),
      bookingId: json['bookingId'],
    );
  }
}
