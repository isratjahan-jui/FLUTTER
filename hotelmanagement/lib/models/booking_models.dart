enum BookingStatus { PENDING, CONFIRMED, CHECKED_IN, CHECKED_OUT, CANCELLED, NO_SHOW, EXPIRED }
enum PaymentStatus { PENDING, PAID, FAILED, UNPAID, REFUNDED }
enum PaymentType { FULL_ADVANCE, PARTIAL_ADVANCE, CASH_ON_STAY }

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

class Payment {
  final int id;
  final double amount;
  final PaymentStatus status;
  final PaymentType type;
  final String? transactionId;
  final int bookingId;

  Payment({
    required this.id,
    required this.amount,
    required this.status,
    required this.type,
    this.transactionId,
    required this.bookingId,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status']),
      type: _parseType(json['paymentType']),
      transactionId: json['transactionId'],
      bookingId: json['bookingId'],
    );
  }

  static PaymentStatus _parseStatus(String? status) {
    switch (status) {
      case 'PAID': return PaymentStatus.PAID;
      case 'FAILED': return PaymentStatus.FAILED;
      case 'REFUNDED': return PaymentStatus.REFUNDED;
      case 'UNPAID': return PaymentStatus.UNPAID;
      case 'PENDING':
      default: return PaymentStatus.PENDING;
    }
  }

  static PaymentType _parseType(String? type) {
    switch (type) {
      case 'PARTIAL_ADVANCE': return PaymentType.PARTIAL_ADVANCE;
      case 'CASH_ON_STAY': return PaymentType.CASH_ON_STAY;
      case 'FULL_ADVANCE':
      default: return PaymentType.FULL_ADVANCE;
    }
  }
}
