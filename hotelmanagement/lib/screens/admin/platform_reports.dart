import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/report_provider.dart';

class AdminPlatformReportsScreen extends StatefulWidget {
  const AdminPlatformReportsScreen({super.key});

  @override
  State<AdminPlatformReportsScreen> createState() => _AdminPlatformReportsScreenState();
}

class _AdminPlatformReportsScreenState extends State<AdminPlatformReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().fetchPlatformSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = context.watch<ReportProvider>();
    final report = reportProvider.currentReport;

    return Scaffold(
      appBar: AppBar(title: const Text('Platform Analytics')),
      body: reportProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : report == null
              ? const Center(child: Text('No report data available.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSummaryCard('Total Platform Revenue', 'BDT ${report['totalRevenue']}', Icons.payments, Colors.green),
                    _buildSummaryCard('Total Platform Commission', 'BDT ${report['totalCommission']}', Icons.account_balance, Colors.blue),
                    _buildSummaryCard('Active Bookings', report['activeBookings'].toString(), Icons.book, Colors.orange),
                    _buildSummaryCard('Total Registered Hotels', report['totalHotels'].toString(), Icons.hotel, Colors.purple),
                    _buildSummaryCard('Total Registered Users', report['totalUsers'].toString(), Icons.people, Colors.teal),
                  ],
                ),
    );
  }

  Widget _buildSummaryCard(String label, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, color: color)),
        title: Text(label),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}
