enum UserRole { ADMIN, HOTEL_OWNER, CUSTOMER }

class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final UserRole role;
  final int? hotelId;
  final String? hotelName;
  final int? ownerId;
  final String? ownerName;

  final String? profileImage;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.hotelId,
    this.hotelName,
    this.ownerId,
    this.ownerName,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['userId'] ?? json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      role: _parseRole(json['role']),
      hotelId: json['hotelId'],
      hotelName: json['hotelName'],
      ownerId: json['ownerId'],
      ownerName: json['ownerName'],
      profileImage: json['profileImage'] ?? json['profileImagePath'] ?? json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'hotelId': hotelId,
      'hotelName': hotelName,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'profileImage': profileImage,
    };
  }

  static UserRole _parseRole(String? roleStr) {
    switch (roleStr) {
      case 'ADMIN':
        return UserRole.ADMIN;
      case 'HOTEL_OWNER':
        return UserRole.HOTEL_OWNER;
      case 'CUSTOMER':
      default:
        return UserRole.CUSTOMER;
    }
  }
}
