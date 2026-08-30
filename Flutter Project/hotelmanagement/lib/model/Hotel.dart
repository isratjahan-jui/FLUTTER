enum HotelStatus { PENDING_APPROVAL, APPROVED, ACTIVE, INACTIVE, REJECTED }

class Hotel {
  final int id;
  final String name;
  final String? address;
  final String? city;
  final String? description;
  final String? mainImageUrl;
  final double rating;
  final HotelStatus status;
  final int ownerId;

  Hotel({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.description,
    this.mainImageUrl,
    this.rating = 0.0,
    required this.status,
    required this.ownerId,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      city: json['city'],
      description: json['description'],
      mainImageUrl: json['mainImageUrl'],
      rating: (json['rating'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status']),
      ownerId: json['ownerId'] ?? 0,
    );
  }

  static HotelStatus _parseStatus(String? status) {
    switch (status) {
      case 'APPROVED': return HotelStatus.APPROVED;
      case 'ACTIVE': return HotelStatus.ACTIVE;
      case 'REJECTED': return HotelStatus.REJECTED;
      case 'PENDING_APPROVAL':
      default: return HotelStatus.PENDING_APPROVAL;
    }
  }
}
