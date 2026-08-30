class Review {
  final int id;
  final String comment;
  final int rating;
  final String status; // PENDING, APPROVED, REJECTED
  final String customerName;
  final String hotelName;
  final int hotelId;

  Review({
    required this.id,
    required this.comment,
    required this.rating,
    required this.status,
    required this.customerName,
    required this.hotelName,
    required this.hotelId,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      comment: json['comment'] ?? '',
      rating: json['rating'] ?? 0,
      status: json['status'] ?? 'PENDING',
      customerName: json['customerName'] ?? 'Anonymous',
      hotelName: json['hotelName'] ?? 'Unknown Hotel',
      hotelId: json['hotelId'],
    );
  }
}
