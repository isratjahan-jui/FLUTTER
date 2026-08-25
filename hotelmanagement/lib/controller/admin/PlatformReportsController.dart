import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/ReportService.dart';

class PlatformReportsController extends StatefulWidget {
  const PlatformReportsController({super.key});

  @override
  State<PlatformReportsController> createState() => _PlatformReportsControllerState();
}

class _PlatformReportsControllerState extends State<PlatformReportsController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportService>().fetchPlatformSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportService = context.watch<ReportService>();
    final report = reportService.currentReport;

    return Scaffold(
      appBar: AppBar(title: const Text('Platform Analytics')),
      body: reportService.isLoading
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
