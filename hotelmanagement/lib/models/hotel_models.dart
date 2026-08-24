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

class Facility {
  final int id;
  final String name;
  final String? icon;

  Facility({required this.id, required this.name, this.icon});

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      id: json['id'],
      // Backend FacilityResponseDTO field is "facilityName"
      name: json['facilityName'] ?? json['name'],
      icon: json['icon'],
    );
  }
}

class Gallery {
  final int id;
  final String imageUrl;
  final String? category;

  Gallery({required this.id, required this.imageUrl, this.category});

  factory Gallery.fromJson(Map<String, dynamic> json) {
    return Gallery(
      id: json['id'],
      imageUrl: json['imageUrl'],
      category: json['category'],
    );
  }
}

class Location {
  final int id;
  final String name;
  final String type; // Division, District, Upazila, Place

  Location({required this.id, required this.name, required this.type});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      // Backend LocationResponseDTO field is "locationName"
      name: json['locationName'] ?? json['name'],
      type: json['locationType'] ?? 'Place',
    );
  }
}
