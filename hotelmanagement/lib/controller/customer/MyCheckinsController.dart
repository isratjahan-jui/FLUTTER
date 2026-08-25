import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/DioConfig.dart';
import '../../config/ApiEndpoints.dart';
import '../../service/AuthService.dart';

/// Customer-facing upcoming check-in / check-out list.
/// Backend: GET /api/bookings/checkin-checkout (CUSTOMER + ADMIN)
class MyCheckinsController extends StatefulWidget {
  const MyCheckinsController({super.key});

  @override
  State<MyCheckinsController> createState() => _MyCheckinsControllerState();
}

class _CheckInEntry {
  final int bookingId;
  final String hotelName;
  final String roomType;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final String status;
  final num totalAmount;
  final num dueAmount;

  _CheckInEntry({
    required this.bookingId,
    required this.hotelName,
    required this.roomType,
    this.checkInDate,
    this.checkOutDate,
    required this.status,
    required this.totalAmount,
    required this.dueAmount,
  });

  factory _CheckInEntry.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v is num) return DateTime.fromMillisecondsSinceEpoch(v.toInt());
      if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
      return null;
    }

    return _CheckInEntry(
      bookingId: (json['bookingId'] as num?)?.toInt() ?? 0,
      hotelName: json['hotelName'] ?? '',
      roomType: json['roomType'] ?? '',
      checkInDate: parseDate(json['checkInDate']),
      checkOutDate: parseDate(json['checkOutDate']),
      status: json['bookingStatus'] ?? '',
      totalAmount: json['totalAmount'] as num? ?? 0,
      dueAmount: json['dueAmount'] as num? ?? 0,
    );
  }
}

class _MyCheckinsControllerState extends State<MyCheckinsController> {
  List<_CheckInEntry> _entries = [];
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
      final response = await DioConfig().get(
        '${ApiEndpoints.bookings}/checkin-checkout',
        queryParameters: {'customerId': customerId},
      );
      setState(() {
        _entries = (response.data as List)
            .map((e) => _CheckInEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load check-in details';
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'CONFIRMED':
      case 'CHECKED_IN':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'CANCELLED':
      case 'NO_SHOW':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  String _fmt(DateTime? d) =>
      d == null ? '-' : '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    // touch provider so lint sees the import used consistently with other screens
    context.watch<AuthService>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Check-in / Check-out')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _entries.isEmpty
                  ? const Center(child: Text('No upcoming check-ins'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _entries.length,
                        itemBuilder: (context, index) {
                          final e = _entries[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              title: Text(e.hotelName),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Room: ${e.roomType}'),
                                  Text('In: ${_fmt(e.checkInDate)}  ·  Out: ${_fmt(e.checkOutDate)}'),
                                  Text('Total: BDT ${e.totalAmount}  ·  Due: BDT ${e.dueAmount}'),
                                ],
                              ),
                              trailing: Chip(
                                label: Text(e.status),
                                backgroundColor: _statusColor(e.status).withValues(alpha: 0.15),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
