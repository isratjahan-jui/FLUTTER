import 'hotel_models.dart';

class Wishlist {
  final int id;
  final int customerId;
  final Hotel hotel;

  Wishlist({
    required this.id,
    required this.customerId,
    required this.hotel,
  });

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    return Wishlist(
      id: json['id'],
      customerId: json['customerId'],
      hotel: Hotel.fromJson(json['hotel']),
    );
  }
}
