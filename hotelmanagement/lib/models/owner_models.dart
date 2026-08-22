class OwnerDashboardStats {
  final int totalBookings;
  final double totalRevenue;
  final int activeRooms;
  final int pendingApprovals;
  final List<RevenueData> revenueHistory;

  OwnerDashboardStats({
    required this.totalBookings,
    required this.totalRevenue,
    required this.activeRooms,
    required this.pendingApprovals,
    required this.revenueHistory,
  });

  factory OwnerDashboardStats.fromJson(Map<String, dynamic> json) {
    return OwnerDashboardStats(
      totalBookings: json['totalBookings'] ?? 0,
      totalRevenue: (json['totalRevenue'] ?? 0.0).toDouble(),
      activeRooms: json['activeRooms'] ?? 0,
      pendingApprovals: json['pendingApprovals'] ?? 0,
      revenueHistory: (json['revenueHistory'] as List? ?? [])
          .map((e) => RevenueData.fromJson(e))
          .toList(),
    );
  }
}

class RevenueData {
  final String date;
  final double amount;

  RevenueData({required this.date, required this.amount});

  factory RevenueData.fromJson(Map<String, dynamic> json) {
    return RevenueData(
      date: json['date'],
      amount: (json['amount'] ?? 0.0).toDouble(),
    );
  }
}
