class Coupon {
  final int id;
  final String code;
  final double discountValue;
  final String discountType; // PERCENTAGE or FIXED_AMOUNT
  final DateTime? validFrom;
  final DateTime validUntil;
  final int? usageLimit;
  final int? usedCount;
  final int? hotelId;
  final bool isActive;

  Coupon({
    required this.id,
    required this.code,
    required this.discountValue,
    required this.discountType,
    this.validFrom,
    required this.validUntil,
    this.usageLimit,
    this.usedCount,
    this.hotelId,
    required this.isActive,
  });

  bool get isPercentage => discountType == 'PERCENTAGE';
  double get displayValue => discountValue;
  double? get discountPercent => isPercentage ? discountValue : null;
  double? get discountAmount => !isPercentage ? discountValue : null;

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'],
      code: json['code'],
      discountValue: (json['discountValue'] ?? 0.0).toDouble(),
      discountType: json['discountType'] ?? 'PERCENTAGE',
      validFrom: json['validFrom'] != null ? DateTime.parse(json['validFrom']) : null,
      validUntil: DateTime.parse(json['validUntil'] ?? json['expiryDate']),
      usageLimit: json['usageLimit'],
      usedCount: json['usedCount'],
      hotelId: json['hotelId'],
      isActive: json['active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'discountValue': discountValue,
    'discountType': discountType,
    'validFrom': validFrom?.toIso8601String().split('T')[0],
    'validUntil': validUntil.toIso8601String().split('T')[0],
    'usageLimit': usageLimit,
    'usedCount': usedCount,
    'hotelId': hotelId,
    'active': isActive,
  };

  Map<String, dynamic> toRequestJson() => toJson();

  double calculateDiscount(double amount) {
    if (isPercentage) {
      return amount * (discountValue / 100);
    } else {
      return discountValue;
    }
  }
}
