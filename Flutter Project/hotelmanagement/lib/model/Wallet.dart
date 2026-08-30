class Wallet {
  final int id;
  final double balance;
  final int userId;

  Wallet({required this.id, required this.balance, required this.userId});

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'],
      balance: (json['balance'] ?? 0.0).toDouble(),
      userId: json['userId'],
    );
  }
}
