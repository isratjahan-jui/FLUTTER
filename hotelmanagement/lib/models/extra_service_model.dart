enum ServiceStatus { PENDING, COMPLETED, CANCELLED }

class ExtraService {
  final int id;
  final String name;
  final double price;
  final String? description;
  final ServiceStatus status;
  final int? hotelId;
  final int? bookingId;

  ExtraService({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.status = ServiceStatus.PENDING,
    this.hotelId,
    this.bookingId,
  });

  factory ExtraService.fromJson(Map<String, dynamic> json) {
    return ExtraService(
      id: json['id'],
      name: json['name'],
      price: (json['price'] ?? 0.0).toDouble(),
      description: json['description'],
      status: _parseStatus(json['status']),
      hotelId: json['hotelId'],
      bookingId: json['bookingId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'status': status.name,
      'hotelId': hotelId,
      'bookingId': bookingId,
    };
  }

  static ServiceStatus _parseStatus(String? status) {
    switch (status) {
      case 'COMPLETED': return ServiceStatus.COMPLETED;
      case 'CANCELLED': return ServiceStatus.CANCELLED;
      case 'PENDING':
      default: return ServiceStatus.PENDING;
    }
  }
}
