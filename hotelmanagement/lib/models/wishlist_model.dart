import 'hotel_models.dart';

class Wishlist {
  final int id;
  final int customerId;
  final int hotelId;
  final String? hotelName;
  final String? hotelImage;
  final String? hotelAddress;
  final Hotel hotel;

  Wishlist({
    required this.id,
    required this.customerId,
    required this.hotelId,
    this.hotelName,
    this.hotelImage,
    this.hotelAddress,
    required this.hotel,
  });

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    // Backend WishlistResponseDTO is FLAT (hotelId/hotelName/hotelImage/
    // hotelAddress) — there is no nested "hotel" object. Synthesize a
    // display-only Hotel so existing UI widgets keep working.
    final int parsedHotelId = (json['hotelId'] as num?)?.toInt() ?? 0;
    final Hotel synthesizedHotel = Hotel(
      id: parsedHotelId,
      name: json['hotelName'] ?? 'Hotel',
      address: json['hotelAddress'],
      mainImageUrl: json['hotelImage'],
      status: HotelStatus.APPROVED, // display-only; wishlist lists saved hotels
      ownerId: 0, // not provided by the DTO; unused in list rendering
    );

    return Wishlist(
      id: (json['id'] as num?)?.toInt() ?? 0,
      customerId: (json['customerId'] as num?)?.toInt() ?? 0,
      hotelId: parsedHotelId,
      hotelName: json['hotelName'],
      hotelImage: json['hotelImage'],
      hotelAddress: json['hotelAddress'],
      hotel: synthesizedHotel,
    );
  }
}
