import 'BookingRoom.dart';

enum BookingStatus { PENDING, CONFIRMED, CHECKED_IN, CHECKED_OUT, CANCELLED, NO_SHOW, EXPIRED }

class Booking {
  final int id;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final double totalAmount;
  final BookingStatus status;
  final int customerId;
  final int hotelId;
  final String? hotelName;
  final List<BookingRoom> rooms;

  Booking({
    required this.id,
    required this.checkInDate,
    required this.checkOutDate,
    required this.totalAmount,
    required this.status,
    required this.customerId,
    required this.hotelId,
    this.hotelName,
    this.rooms = const [],
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      checkInDate: DateTime.parse(json['checkInDate']),
      checkOutDate: DateTime.parse(json['checkOutDate']),
      totalAmount: (json['totalPrice'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status']),
      customerId: json['customerId'],
      hotelId: json['hotelId'],
      hotelName: json['hotelName'],
      rooms: (json['bookingRooms'] as List? ?? [])
          .map((e) => BookingRoom.fromJson(e))
          .toList(),
    );
  }

  static BookingStatus _parseStatus(String? status) {
    switch (status) {
      case 'CONFIRMED': return BookingStatus.CONFIRMED;
      case 'CHECKED_IN': return BookingStatus.CHECKED_IN;
      case 'CHECKED_OUT': return BookingStatus.CHECKED_OUT;
      case 'CANCELLED': return BookingStatus.CANCELLED;
      case 'NO_SHOW': return BookingStatus.NO_SHOW;
      case 'EXPIRED': return BookingStatus.EXPIRED;
      case 'PENDING':
      default: return BookingStatus.PENDING;
    }
  }
}
