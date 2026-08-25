enum RoomType { SINGLE, DOUBLE, DELUXE, SUITE, PRESIDENTIAL }
enum RoomStatus { AVAILABLE, BOOKED, OCCUPIED, MAINTENANCE, UNAVAILABLE }

class Room {
  final int id;
  final String roomNumber;
  final RoomType type;
  final double pricePerNight;
  final int capacity;
  final RoomStatus status;
  final String? imageUrl;
  final int hotelId;

  Room({
    required this.id,
    required this.roomNumber,
    required this.type,
    required this.pricePerNight,
    required this.capacity,
    required this.status,
    this.imageUrl,
    required this.hotelId,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'],
      roomNumber: json['roomNumber'],
      type: _parseType(json['roomType']),
      pricePerNight: (json['price'] ?? 0.0).toDouble(),
      capacity: json['capacity'] ?? 2,
      status: _parseStatus(json['status']),
      imageUrl: json['imageUrl'],
      hotelId: json['hotelId'],
    );
  }

  static RoomType _parseType(String? type) {
    switch (type) {
      case 'SINGLE': return RoomType.SINGLE;
      case 'DELUXE': return RoomType.DELUXE;
      case 'SUITE': return RoomType.SUITE;
      case 'PRESIDENTIAL': return RoomType.PRESIDENTIAL;
      case 'DOUBLE':
      default: return RoomType.DOUBLE;
    }
  }

  static RoomStatus _parseStatus(String? status) {
    switch (status) {
      case 'BOOKED': return RoomStatus.BOOKED;
      case 'OCCUPIED': return RoomStatus.OCCUPIED;
      case 'MAINTENANCE': return RoomStatus.MAINTENANCE;
      case 'UNAVAILABLE': return RoomStatus.UNAVAILABLE;
      case 'AVAILABLE':
      default: return RoomStatus.AVAILABLE;
    }
  }
}
