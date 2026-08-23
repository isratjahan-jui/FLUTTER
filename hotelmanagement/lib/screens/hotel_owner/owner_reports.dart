import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';

class OwnerReportsScreen extends StatefulWidget {
  const OwnerReportsScreen({super.key});

  @override
  State<OwnerReportsScreen> createState() => _OwnerReportsScreenState();
}

class _OwnerReportsScreenState extends State<OwnerReportsScreen> {
  String _selectedType = 'MONTHLY';
  final List<String> _reportTypes = ['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'];

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() {
    final hotelId = context.read<AuthProvider>().user?.hotelId;
    if (hotelId != null) {
      context.read<ReportProvider>().fetchHotelReport(hotelId, _selectedType);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = context.watch<ReportProvider>();
    final report = reportProvider.currentReport;

    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Reports')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedType,
              items: _reportTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) {
                setState(() => _selectedType = v!);
                _loadReport();
              },
              decoration: const InputDecoration(labelText: 'Report Type'),
            ),
          ),
          Expanded(
            child: reportProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : report == null
                    ? const Center(child: Text('No data found for this period.'))
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildReportItem('Total Bookings', report['totalBookings'].toString()),
                          _buildReportItem('Total Revenue', 'BDT ${report['totalRevenue']}'),
                          _buildReportItem('Occupancy Rate', '${report['occupancyRate']}%'),
                          _buildReportItem('New Reviews', report['reviewCount'].toString()),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportItem(String label, String value) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
    );
  }
}
