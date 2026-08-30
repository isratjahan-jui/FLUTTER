class BookingRoom {
  final int id;
  final int roomId;
  final String? roomNumber;
  final double price;

  BookingRoom({required this.id, required this.roomId, this.roomNumber, required this.price});

  factory BookingRoom.fromJson(Map<String, dynamic> json) {
    return BookingRoom(
      id: json['id'],
      roomId: json['roomId'],
      roomNumber: json['roomNumber'],
      price: (json['price'] ?? 0.0).toDouble(),
    );
  }
}
