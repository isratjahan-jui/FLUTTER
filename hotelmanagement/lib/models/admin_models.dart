class AdminStats {
  final int totalHotels;
  final int pendingHotels;
  final int totalUsers;
  final double totalPlatformRevenue;
  final double totalCommission;

  AdminStats({
    required this.totalHotels,
    required this.pendingHotels,
    required this.totalUsers,
    required this.totalPlatformRevenue,
    required this.totalCommission,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalHotels: json['totalHotels'] ?? 0,
      pendingHotels: json['pendingHotels'] ?? 0,
      totalUsers: json['totalUsers'] ?? 0,
      totalPlatformRevenue: (json['totalPlatformRevenue'] ?? 0.0).toDouble(),
      totalCommission: (json['totalCommission'] ?? 0.0).toDouble(),
    );
  }
}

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
