class Coupon {
  final int id;
  final String code;
  final double discountValue;
  final String discountType; // PERCENTAGE or FIXED_AMOUNT
  final DateTime expiryDate;
  final int? hotelId;
  final bool isActive;

  Coupon({
    required this.id,
    required this.code,
    required this.discountValue,
    required this.discountType,
    required this.expiryDate,
    this.hotelId,
    required this.isActive,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'],
      code: json['code'],
      discountValue: (json['discountValue'] ?? 0.0).toDouble(),
      discountType: json['discountType'] ?? 'PERCENTAGE',
      expiryDate: DateTime.parse(json['expiryDate']),
      hotelId: json['hotelId'],
      isActive: json['active'] ?? true,
    );
  }

  double calculateDiscount(double amount) {
    if (discountType == 'PERCENTAGE') {
      return amount * (discountValue / 100);
    } else {
      return discountValue;
    }
  }
}
