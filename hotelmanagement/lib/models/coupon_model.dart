class Coupon {
  final int id;
  final String code;
  final double? discountPercent;
  final double? discountAmount;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final int? usageLimit;
  final int? usedCount;
  final int? hotelId;
  final bool isActive;

  Coupon({
    required this.id,
    required this.code,
    this.discountPercent,
    this.discountAmount,
    this.validFrom,
    this.validUntil,
    this.usageLimit,
    this.usedCount,
    this.hotelId,
    required this.isActive,
  });

  bool get isPercentage => discountPercent != null;

  /// Value to display (percent number or flat amount).
  double get displayValue => discountPercent ?? discountAmount ?? 0;

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'],
      code: json['code'] ?? '',
      // Backend CouponResponseDTO: discountPercent / discountAmount / validUntil
      discountPercent: (json['discountPercent'] as num?)?.toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble(),
      validFrom: json['validFrom'] != null ? DateTime.parse(json['validFrom']) : null,
      validUntil: json['validUntil'] != null ? DateTime.parse(json['validUntil']) : null,
      usageLimit: json['usageLimit'],
      usedCount: json['usedCount'],
      hotelId: json['hotelId'],
      isActive: json['active'] ?? true,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'code': code,
      'discountPercent': discountPercent,
      'discountAmount': discountAmount,
      'validFrom': validFrom?.toIso8601String(),
      'validUntil': validUntil?.toIso8601String(),
      'usageLimit': usageLimit,
      if (hotelId != null) 'hotelId': hotelId,
    };
  }

  double calculateDiscount(double amount) {
    if (discountPercent != null) {
      return amount * (discountPercent! / 100);
    }
    return discountAmount ?? 0;
  }
}
