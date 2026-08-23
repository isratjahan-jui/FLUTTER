import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/support_provider.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchGlobalStats();
      context.read<SupportProvider>().fetchStats();
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        context.read<NotificationProvider>().subscribeToNotifications(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final adminProvider = context.watch<AdminProvider>();
    final stats = adminProvider.stats;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          Consumer<NotificationProvider>(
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
      body: adminProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Platform Overview',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.3,
                    children: [
                      _buildStatCard('Total Hotels', stats?.totalHotels.toString() ?? '0', Icons.hotel, Colors.blue),
                      _buildStatCard('Total Users', stats?.totalUsers.toString() ?? '0', Icons.people, Colors.green),
                      _buildStatCard('Support Tickets', context.watch<SupportProvider>().stats['total']?.toString() ?? '0', Icons.help, Colors.orange),
                      _buildStatCard('Commission (BDT)', stats?.totalCommission.toString() ?? '0', Icons.account_balance_wallet, Colors.purple),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text('Management Tools',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildToolList(context),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildToolList(BuildContext context) {
    return Column(
      children: [
        _buildToolTile(context, 'Platform Analytics', Icons.analytics, Colors.purple, '/admin/reports'),
        _buildToolTile(context, 'Financial Management', Icons.account_balance, Colors.green, '/admin/finance'),
        _buildToolTile(context, 'Receipt Lookup', Icons.search, Colors.teal, '/admin/receipt-lookup'),
        _buildToolTile(context, 'Send Notifications', Icons.broadcast_on_personal, Colors.red, '/admin/broadcast'),
        _buildToolTile(context, 'Pending Hotel Approvals', Icons.approval, Colors.orange, '/admin/pending-hotels'),
        _buildToolTile(context, 'Review Moderation', Icons.rate_review, Colors.blue, '/admin/reviews'),
        _buildToolTile(context, 'User Management', Icons.manage_accounts, Colors.green, '/admin/users'),
        _buildToolTile(context, 'Audit Logs', Icons.history, Colors.grey, '/admin/audit'),
      ],
    );
  }

  Widget _buildToolTile(BuildContext context, String title, IconData icon, Color color, String route) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => context.push(route),
      ),
    );
  }
}
