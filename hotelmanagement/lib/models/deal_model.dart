enum DealType { PERCENTAGE, FIXED_AMOUNT, SEASONAL }

class Deal {
  final int id;
  final String title;
  final String? description;
  final DealType type;
  final double? discountPercent;
  final double? discountAmount;
  final DateTime startDate;
  final DateTime endDate;
  final int? hotelId;
  final int? roomId;
  final bool isActive;

  Deal({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    this.discountPercent,
    this.discountAmount,
    required this.startDate,
    required this.endDate,
    this.hotelId,
    this.roomId,
    this.isActive = true,
  });

  /// Active discount value depending on deal type (percent or flat amount).
  double get value =>
      type == DealType.PERCENTAGE ? (discountPercent ?? 0) : (discountAmount ?? 0);

  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      id: json['id'],
      // Backend DealsResponseDTO field is "dealTitle", not "title"
      title: json['dealTitle'] ?? '',
      description: json['description'],
      type: _parseType(json['dealType']),
      discountPercent: (json['discountPercent'] as num?)?.toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble(),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      hotelId: json['hotelId'],
      roomId: json['roomId'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'dealTitle': title,
      'description': description,
      'discountPercent': type == DealType.PERCENTAGE ? discountPercent : null,
      'discountAmount': type == DealType.PERCENTAGE ? null : discountAmount,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      if (hotelId != null) 'hotelId': hotelId,
      'roomId': roomId,
      'dealType': type.name,
    };
  }

  static DealType _parseType(String? type) {
    switch (type) {
      case 'PERCENTAGE': return DealType.PERCENTAGE;
      case 'FIXED_AMOUNT': return DealType.FIXED_AMOUNT;
      case 'SEASONAL': return DealType.SEASONAL;
      default: return DealType.PERCENTAGE;
    }
  }

  double calculateDiscount(double originalPrice) {
    if (type == DealType.PERCENTAGE) {
      return originalPrice * ((discountPercent ?? 0) / 100);
    } else {
      return discountAmount ?? 0;
    }
  }
}
