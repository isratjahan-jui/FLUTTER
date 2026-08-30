import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/AppColors.dart';
import '../../config/ResponsiveUtil.dart';
import '../../service/AuthService.dart';
import '../../service/AdminService.dart';
import '../../service/NotificationService.dart';
import '../../service/SupportService.dart';
import '../shared/CustomCard.dart';

class AdminDashboardController extends StatefulWidget {
  const AdminDashboardController({super.key});

  @override
  State<AdminDashboardController> createState() => _AdminDashboardControllerState();
}

class _AdminDashboardControllerState extends State<AdminDashboardController> {
  @override
  void initState() {
    super.initState();
    _refreshStats();
  }

  void _refreshStats() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminService>().fetchGlobalStats();
      context.read<SupportService>().fetchStats();
      final auth = context.read<AuthService>();
      if (auth.isAuthenticated) {
        context.read<NotificationService>().subscribeToNotifications(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final adminService = context.watch<AdminService>();
    final stats = adminService.stats;
    final horizontalPadding = ResponsiveUtil.getHorizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Admin Console',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          Consumer<NotificationService>(
            builder: (context, np, _) => Badge(
              label: Text(np.unreadCount.toString()),
              isLabelVisible: np.unreadCount > 0,
              child: IconButton(
                icon: const Icon(Icons.notifications_active_outlined, color: AppColors.textPrimary),
                onPressed: () => context.push('/notifications'),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.power_settings_new_rounded, color: AppColors.error),
            onPressed: () => authService.logout(),
          ),
          SizedBox(width: horizontalPadding),
        ],
      ),
      body: adminService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _refreshStats(),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Platform Health',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 20),
                    _buildStatsGrid(context, stats),
                    const SizedBox(height: 32),
                    _buildAlertsSection(context, stats),
                    const SizedBox(height: 32),
                    const Text(
                      'System Tools',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    _buildToolGrid(context),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, dynamic stats) {
    int columns = ResponsiveUtil.isMobile(context) ? 2 : 4;

    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        SummaryTile(
          title: 'Total Hotels',
          value: stats?.totalHotels.toString() ?? '0',
          icon: Icons.apartment_rounded,
          gradient: AppColors.gradientBlue,
        ),
        SummaryTile(
          title: 'Total Users',
          value: stats?.totalUsers.toString() ?? '0',
          icon: Icons.groups_rounded,
          gradient: AppColors.gradientGreen,
        ),
        SummaryTile(
          title: 'Tickets',
          value: context.watch<SupportService>().stats['total']?.toString() ?? '0',
          icon: Icons.support_agent_rounded,
          gradient: AppColors.gradientOrange,
        ),
        SummaryTile(
          title: 'Platform Rev.',
          value: '৳${stats?.totalCommission ?? 0}',
          icon: Icons.account_balance_rounded,
          gradient: AppColors.gradientPurple,
        ),
      ],
    );
  }

  Widget _buildAlertsSection(BuildContext context, dynamic stats) {
    int pendingHotels = stats?.pendingHotels ?? 0;
    if (pendingHotels == 0) return const SizedBox.shrink();

    return CustomCard(
      color: AppColors.statusBg(AppColors.error),
      padding: const EdgeInsets.all(16),
      shadows: [],
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$pendingHotels Hotels Awaiting Approval',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const Text(
                  'Immediate action required to expand inventory.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/admin/pending-hotels'),
            child: const Text('Review Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildToolGrid(BuildContext context) {
    final tools = [
      {'title': 'Analytics', 'icon': Icons.insights_rounded, 'color': AppColors.primary, 'route': '/admin/reports'},
      {'title': 'Finance', 'icon': Icons.payments_rounded, 'color': AppColors.accent, 'route': '/admin/finance'},
      {'title': 'Broadcast', 'icon': Icons.campaign_rounded, 'color': AppColors.secondary, 'route': '/admin/broadcast'},
      {'title': 'Reviews', 'icon': Icons.rate_review_rounded, 'color': AppColors.customerColor, 'route': '/admin/reviews'},
      {'title': 'Users', 'icon': Icons.manage_accounts_rounded, 'color': AppColors.adminColor, 'route': '/admin/users'},
      {'title': 'Audit Logs', 'icon': Icons.history_rounded, 'color': AppColors.textSecondary, 'route': '/admin/audit'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ResponsiveUtil.isMobile(context) ? 3 : 6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return _buildToolButton(
          context,
          tool['title'] as String,
          tool['icon'] as IconData,
          tool['color'] as Color,
          tool['route'] as String,
        );
      },
    );
  }

  Widget _buildToolButton(BuildContext context, String title, IconData icon, Color color, String route) {
    return CustomCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(route),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
