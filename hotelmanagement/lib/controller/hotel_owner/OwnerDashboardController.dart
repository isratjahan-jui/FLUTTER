import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../service/AuthService.dart';
import '../../service/OwnerService.dart';
import '../../service/WalletService.dart';
import '../../service/CommissionService.dart';
import '../../service/NotificationService.dart';
import '../../service/ReceiptService.dart';
import 'package:go_router/go_router.dart';

class OwnerDashboardController extends StatefulWidget {
  const OwnerDashboardController({super.key});

  @override
  State<OwnerDashboardController> createState() => _OwnerDashboardControllerState();
}

class _OwnerDashboardControllerState extends State<OwnerDashboardController> {
  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthService>();
    final ownerProvider = context.watch<OwnerService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          Consumer<NotificationService>(
            builder: (context, np, _) => Badge(
              label: Text(np.unreadCount.toString()),
              isLabelVisible: np.unreadCount > 0,
              child: IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () => context.push('/notifications'),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: ownerProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome, ${authProvider.user?.name}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  _buildStatsGrid(ownerProvider),
                  const SizedBox(height: 24),
                  const Text('Revenue Overview',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildRevenueChart(ownerProvider),
                  const SizedBox(height: 24),
                  const Text('Quick Actions',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildQuickActions(context),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsGrid(OwnerService provider) {
    final stats = provider.stats;
    final wallet = context.watch<WalletService>().wallet;
    final totalCommission = context.watch<CommissionService>().totalCommission;
    final receipts = context.watch<ReceiptService>().receipts;
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Wallet Balance', 'BDT ${wallet?.balance ?? 0}', Icons.account_balance_wallet, Colors.purple),
        _buildStatCard('Receipts', receipts.length.toString(), Icons.receipt, Colors.green),
        _buildStatCard('Total Bookings', stats?.totalBookings.toString() ?? '0', Icons.book, Colors.blue),
        _buildStatCard('Commission Paid', 'BDT $totalCommission', Icons.percent, Colors.redAccent),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(OwnerService provider) {
    final history = provider.stats?.revenueHistory ?? [];
    if (history.isEmpty) return const SizedBox(height: 200, child: Center(child: Text('No revenue data yet')));

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: history.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.amount)).toList(),
              isCurved: true,
              color: Colors.blue,
              barWidth: 3,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        _buildActionButton(context, 'My Hotels', Icons.hotel, '/owner/hotels'),
        _buildActionButton(context, 'Bookings', Icons.list_alt, '/owner/bookings'),
        _buildActionButton(context, 'My Wallet', Icons.wallet, '/owner/wallet'),
        _buildActionButton(context, 'Reports', Icons.bar_chart, '/owner/reports'),
        _buildActionButton(context, 'Services', Icons.settings, '/owner/manage-services/${context.read<AuthService>().user?.hotelId ?? 0}'),
      ],
    );
  }

  Widget _buildActionButton(context, String label, IconData icon, String route) {
    return InkWell(
      onTap: () => context.push(route),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.blue.withValues(alpha: 0.1),
            child: Icon(icon, color: Colors.blue),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
