class RevenueData {
  final String date;
  final double amount;

  RevenueData({required this.date, required this.amount});

  factory RevenueData.fromJson(Map<String, dynamic> json) {
    return RevenueData(
      date: json['date'],
      amount: (json['amount'] ?? 0.0).toDouble(),
    );
  }
}
