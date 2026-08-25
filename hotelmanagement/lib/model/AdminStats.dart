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
