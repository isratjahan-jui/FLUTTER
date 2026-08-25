import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/BookingService.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class MyBookingsController extends StatefulWidget {
  const MyBookingsController({super.key});

  @override
  State<MyBookingsController> createState() => _MyBookingsControllerState();
}

class _MyBookingsControllerState extends State<MyBookingsController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthService>().user?.id;
      if (userId != null) {
        context.read<BookingService>().fetchCustomerBookings(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingService>();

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
                                if (booking.status.name == 'CONFIRMED')
                                  TextButton.icon(
                                    icon: const Icon(Icons.app_registration),
                                    label: const Text('Online Check-in'),
                                    onPressed: () => context.push('/online-checkin/${booking.id}'),
                                  ),
                                if (booking.status.name == 'CHECKED_OUT')
                                  TextButton.icon(
                                    icon: const Icon(Icons.rate_review),
                                    label: const Text('Submit Review'),
                                    onPressed: () => context.push('/submit-review', extra: {
                                      'hotelId': booking.hotelId,
                                      'hotelName': booking.hotelName ?? 'Hotel',
                                    }),
                                  ),
                                if (booking.status.name == 'PENDING' || booking.status.name == 'CONFIRMED')
                                  TextButton(
                                    onPressed: () => _handleCancel(booking.id),
                                    child: const Text('Cancel Booking', style: TextStyle(color: Colors.red)),
                                  ),
                                if (booking.status.name == 'CANCELLED' || booking.status.name == 'EXPIRED')
                                  ElevatedButton(
                                    onPressed: () => _handleRebook(booking.id),
                                    child: const Text('Rebook Stay'),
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

  Future<void> _handleCancel(int bookingId) async {
    final success = await context.read<BookingService>().cancelBooking(bookingId);
    if (success && mounted) {
      final userId = context.read<AuthService>().user?.id;
      context.read<BookingService>().fetchCustomerBookings(userId!);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking cancelled successfully')));
    }
  }

  Future<void> _handleRebook(int bookingId) async {
    // Picking tomorrow as a default for rebook in this simplified flow
    final DateTime start = DateTime.now().add(const Duration(days: 1));
    final DateTime end = DateTime.now().add(const Duration(days: 2));
    final userId = context.read<AuthService>().user?.id;
    if (userId == null) return;

    final success = await context.read<BookingService>().rebook(
      bookingId: bookingId,
      customerId: userId,
      checkIn: start,
      checkOut: end,
    );
    if (success && mounted) {
      context.read<BookingService>().fetchCustomerBookings(userId);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rebooked for tomorrow!')));
    }
  }
}
