enum DealType { PERCENTAGE, FIXED_AMOUNT, SEASONAL }

class Deal {
  final int id;
  final String title;
  final String? description;
  final DealType type;
  final double value;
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
    required this.value,
    required this.startDate,
    required this.endDate,
    this.hotelId,
    this.roomId,
    this.isActive = true,
  });

  double? get discountPercent => type == DealType.PERCENTAGE ? value : null;
  double? get discountAmount => type == DealType.FIXED_AMOUNT ? value : null;

  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: _parseType(json['dealType']),
      value: (json['discountValue'] ?? 0.0).toDouble(),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      hotelId: json['hotelId'],
      roomId: json['roomId'],
      isActive: json['active'] ?? true,
    );
  }

  static DealType _parseType(String? type) {
    switch (type) {
      case 'PERCENTAGE': return DealType.PERCENTAGE;
      case 'FIXED_AMOUNT': return DealType.FIXED_AMOUNT;
      case 'SEASONAL': return DealType.SEASONAL;
      default: return DealType.PERCENTAGE;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dealType': type.name,
    'discountValue': value,
    'startDate': startDate.toIso8601String().split('T')[0],
    'endDate': endDate.toIso8601String().split('T')[0],
    'hotelId': hotelId,
    'roomId': roomId,
    'active': isActive,
  };

  Map<String, dynamic> toRequestJson() => toJson();

  double calculateDiscount(double originalPrice) {
    if (type == DealType.PERCENTAGE) {
      return originalPrice * (value / 100);
    } else {
      return value;
    }
  }
}
