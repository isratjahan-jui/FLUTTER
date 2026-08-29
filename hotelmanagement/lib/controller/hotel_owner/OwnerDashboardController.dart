import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../config/AppColors.dart';
import '../../config/ResponsiveUtil.dart';
import '../../service/AuthService.dart';
import '../../service/OwnerService.dart';
import '../../service/WalletService.dart';
import '../../service/CommissionService.dart';
import '../../service/NotificationService.dart';
import '../../service/ReceiptService.dart';
import '../shared/CustomCard.dart';

class OwnerDashboardController extends StatefulWidget {
  const OwnerDashboardController({super.key});

  @override
  State<OwnerDashboardController> createState() => _OwnerDashboardControllerState();
}

class _OwnerDashboardControllerState extends State<OwnerDashboardController> {
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthService>();
      final ownerId = auth.user?.ownerId;
      final userId = auth.user?.id;
      if (ownerId != null) {
        context.read<OwnerService>().fetchDashboardStats(ownerId);
        context.read<CommissionService>().fetchOwnerCommissions(ownerId);
        context.read<ReceiptService>().fetchHotelReceipts(ownerId);
      }
      if (userId != null) {
        context.read<WalletService>().fetchUserWallet(userId);
        context.read<NotificationService>().subscribeToNotifications(userId);
      }
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthService>();
    final ownerProvider = context.watch<OwnerService>();
    final horizontalPadding = ResponsiveUtil.getHorizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Dashboard',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          Consumer<NotificationService>(
            builder: (context, np, _) => Badge(
              label: Text(np.unreadCount.toString()),
              isLabelVisible: np.unreadCount > 0,
              child: IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                onPressed: () => context.push('/notifications'),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            onPressed: () => authProvider.logout(),
          ),
          SizedBox(width: horizontalPadding),
        ],
      ),
      body: ownerProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _refreshData(),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getGreeting()},',
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                    ),
                    Text(
                      authProvider.user?.name ?? 'Owner',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 24),
                    _buildStatsGrid(context, ownerProvider),
                    const SizedBox(height: 32),
                    _buildChartSection(context, ownerProvider),
                    const SizedBox(height: 32),
                    const Text(
                      'Quick Management',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    _buildQuickActions(context),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, OwnerService provider) {
    final stats = provider.stats;
    final wallet = context.watch<WalletService>().wallet;
    final totalCommission = context.watch<CommissionService>().totalCommission;
    final receipts = context.watch<ReceiptService>().receipts;
    
    int columns = ResponsiveUtil.isMobile(context) ? 2 : 4;

    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        SummaryTile(
          title: 'Wallet Balance',
          value: '৳${wallet?.balance ?? 0}',
          icon: Icons.account_balance_wallet_rounded,
          gradient: AppColors.gradientPurple,
        ),
        SummaryTile(
          title: 'Total Receipts',
          value: receipts.length.toString(),
          icon: Icons.receipt_long_rounded,
          gradient: AppColors.gradientGreen,
        ),
        SummaryTile(
          title: 'Bookings',
          value: stats?.totalBookings.toString() ?? '0',
          icon: Icons.bookmark_added_rounded,
          gradient: AppColors.gradientBlue,
        ),
        SummaryTile(
          title: 'Comm. Paid',
          value: '৳$totalCommission',
          icon: Icons.percent_rounded,
          gradient: AppColors.gradientRose,
        ),
      ],
    );
  }

  Widget _buildChartSection(BuildContext context, OwnerService provider) {
    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Revenue Analytics',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.statusBg(AppColors.primary),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Last 7 Days',
                  style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildRevenueChart(provider),
        ],
      ),
    );
  }

  Widget _buildRevenueChart(OwnerService provider) {
    final history = provider.stats?.revenueHistory ?? [];
    if (history.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: Text('No analytical data available')));
    }

    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.grey.withValues(alpha: 0.1),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() < history.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        history[value.toInt()].date.split('-').last,
                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: history.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.amount)).toList(),
              isCurved: true,
              gradient: LinearGradient(colors: AppColors.gradientBlue),
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 2,
                  strokeColor: AppColors.primary,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: AppColors.gradientBlue.map((c) => c.withValues(alpha: 0.1)).toList(),
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final List<Map<String, Object>> actions = [
      {'label': 'My Hotels', 'icon': Icons.hotel_rounded, 'route': '/owner/hotels', 'color': AppColors.primary},
      {'label': 'Bookings', 'icon': Icons.list_alt_rounded, 'route': '/owner/bookings', 'color': AppColors.accent},
      {'label': 'Wallet', 'icon': Icons.account_balance_wallet_rounded, 'route': '/owner/wallet', 'color': AppColors.secondary},
      {'label': 'Reports', 'icon': Icons.bar_chart_rounded, 'route': '/owner/reports', 'color': AppColors.adminColor},
      {'label': 'Add Room', 'icon': Icons.add_circle_outline_rounded, 'route': '/owner/add-room', 'color': AppColors.error},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ResponsiveUtil.isMobile(context) ? 3 : 5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: actions.length,
      itemBuilder: (BuildContext context, int index) {
        final Map<String, Object> action = actions[index];
        return _buildActionButton(
          context,
          action['label'] as String,
          action['icon'] as IconData,
          action['route'] as String,
          action['color'] as Color,
        );
      },
    );
  }

  Widget _buildActionButton(BuildContext context, String label, IconData icon, String route, Color color) {
    return CustomCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(route),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.statusBg(color),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
