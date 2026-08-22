import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/invoice_provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<BookingProvider>().fetchCustomerBookings(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: bookingProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookingProvider.customerBookings.isEmpty
              ? const Center(child: Text('No bookings found.'))
              : ListView.builder(
                  itemCount: bookingProvider.customerBookings.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final booking = bookingProvider.customerBookings[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        title: Text(booking.hotelName ?? 'Hotel #${booking.hotelId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Check-in: ${DateFormat('MMM dd, yyyy').format(booking.checkInDate)}'),
                            Text('Status: ${booking.status.name}', style: TextStyle(color: _getStatusColor(booking.status))),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('Total: BDT ${booking.totalAmount}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const Spacer(),
                                TextButton.icon(
                                  icon: const Icon(Icons.receipt_long),
                                  label: const Text('Invoice'),
                                  onPressed: () => context.push('/invoice/${booking.id}'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Color _getStatusColor(dynamic status) {
    switch (status.name) {
      case 'CONFIRMED': return Colors.green;
      case 'CANCELLED': return Colors.red;
      case 'PENDING': return Colors.orange;
      default: return Colors.black;
    }
  }
}
