import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/DioConfig.dart';
import '../../config/ApiEndpoints.dart';
import '../../service/AuthService.dart';

/// Customer payment history.
/// Backend: GET /api/payments/customer/{customerId} (ADMIN + CUSTOMER)
class MyPaymentsController extends StatefulWidget {
  const MyPaymentsController({super.key});

  @override
  State<MyPaymentsController> createState() => _MyPaymentsControllerState();
}

class _PaymentEntry {
  final int id;
  final String method;
  final num amount;
  final String status;
  final int? bookingId;
  final DateTime? transactionDate;

  _PaymentEntry({
    required this.id,
    required this.method,
    required this.amount,
    required this.status,
    this.bookingId,
    this.transactionDate,
  });

  factory _PaymentEntry.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v is List && v.length >= 3) {
        // Jackson LocalDateTime serializes as [yyyy, M, d, H, m, s]
        return DateTime(
          v[0].toInt(),
          v[1].toInt(),
          v[2].toInt(),
          v.length > 3 ? v[3].toInt() : 0,
          v.length > 4 ? v[4].toInt() : 0,
        );
      }
      if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
      return null;
    }

    return _PaymentEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      method: json['method'] ?? '-',
      amount: json['amount'] as num? ?? 0,
      status: json['status'] ?? '',
      bookingId: (json['bookingId'] as num?)?.toInt(),
      transactionDate: parseDate(json['transactionDate']),
    );
  }
}

class _MyPaymentsControllerState extends State<MyPaymentsController> {
  List<_PaymentEntry> _payments = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final customerId = context.read<AuthService>().user?.id;
    if (customerId == null) {
      setState(() {
        _isLoading = false;
        _error = 'Not logged in';
      });
      return;
    }
    try {
      final response = await DioConfig().get('${ApiEndpoints.apiPrefix}/payments/customer/$customerId');
      setState(() {
        _payments = (response.data as List)
            .map((e) => _PaymentEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load payments';
      });
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'SUCCESS':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'FAILED':
        return Colors.red;
      case 'REFUNDED':
        return Colors.purple;
      default:
        return Colors.blueGrey;
    }
  }

  String _fmt(DateTime? d) =>
      d == null ? '-' : '${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    context.watch<AuthService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _payments.isEmpty
                  ? const Center(child: Text('No payments yet'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _payments.length,
                        itemBuilder: (context, index) {
                          final p = _payments[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const Icon(Icons.receipt_long),
                              title: Text('BDT ${p.amount} · ${p.method}'),
                              subtitle: Text(
                                'Booking #${p.bookingId ?? '-'}\n${_fmt(p.transactionDate)}',
                              ),
                              isThreeLine: true,
                              trailing: Chip(
                                label: Text(p.status),
                                backgroundColor: _statusColor(p.status).withValues(alpha: 0.15),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
