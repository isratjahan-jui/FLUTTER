import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/owner_provider.dart';
import '../../providers/booking_provider.dart';
import 'package:intl/intl.dart';

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  void _loadBookings() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ownerId = context.read<AuthProvider>().user?.ownerId;
      if (ownerId != null) {
        context.read<OwnerProvider>().fetchOwnerBookings(ownerId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerProvider>();
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Bookings')),
      body: ownerProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ownerProvider.ownerBookings.length,
              itemBuilder: (context, index) {
                final booking = ownerProvider.ownerBookings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text('Booking #${booking.id} - ${booking.status.name}'),
                    subtitle: Text('Check-in: ${DateFormat('MMM dd').format(booking.checkInDate)}'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                if (booking.status.name == 'CONFIRMED')
                                  ElevatedButton(
                                    onPressed: () => _updateStatus(booking.id, 'CHECKED_IN'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                    child: const Text('Check-in'),
                                  ),
                                if (booking.status.name == 'CHECKED_IN')
                                  ElevatedButton(
                                    onPressed: () => _handleExpressCheckout(booking.id),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                                    child: const Text('Exp. Check-out'),
                                  ),
                                if (booking.status.name == 'PENDING' || booking.status.name == 'CONFIRMED')
                                  TextButton(
                                    onPressed: () => _handleNoShow(booking.id),
                                    child: const Text('No Show', style: TextStyle(color: Colors.orange)),
                                  ),
                                if (booking.status.name != 'CANCELLED' && booking.status.name != 'CHECKED_OUT')
                                  TextButton(
                                    onPressed: () => _handleCancel(booking.id),
                                    child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                                  ),
                                if (booking.status.name == 'CANCELLED' || booking.status.name == 'EXPIRED')
                                  ElevatedButton(
                                    onPressed: () => _handleRebook(booking.id),
                                    child: const Text('Rebook'),
                                  ),
                                ElevatedButton(
                                  onPressed: () => _showExtraChargeDialog(booking.id),
                                  child: const Text('+ Extra Charge'),
                                ),
                              ],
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

  Future<void> _updateStatus(int bookingId, String status) async {
    final success = await context.read<OwnerProvider>().updateBookingStatus(bookingId, status);
    if (!context.mounted) return;
    if (success) {
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $status')));
    }
  }

  Future<void> _handleExpressCheckout(int bookingId) async {
    final success = await context.read<BookingProvider>().expressCheckout(bookingId);
    if (!context.mounted) return;
    if (success) {
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guest checked out (Express)')));
    }
  }

  Future<void> _handleNoShow(int bookingId) async {
    final success = await context.read<BookingProvider>().markNoShow(bookingId);
    if (!context.mounted) return;
    if (success) {
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as No-Show')));
    }
  }

  Future<void> _handleCancel(int bookingId) async {
    final success = await context.read<BookingProvider>().cancelBooking(bookingId);
    if (!context.mounted) return;
    if (success) {
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking cancelled')));
    }
  }

  Future<void> _handleRebook(int bookingId) async {
    // For rebook, we need to pick new dates. This is a simplified version.
    final DateTime now = DateTime.now();
    final success = await context.read<BookingProvider>().rebook(bookingId, now, now.add(const Duration(days: 1)));
    if (!context.mounted) return;
    if (success) {
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking rebooked for tomorrow')));
    }
  }

  void _showExtraChargeDialog(int bookingId) {
    final _amountController = TextEditingController();
    final _noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Extra Charge'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _amountController, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
            TextField(controller: _noteController, decoration: const InputDecoration(labelText: 'Reason/Note')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await context.read<BookingProvider>().addExtraCharges(bookingId, double.parse(_amountController.text), _noteController.text);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Extra charge added')));
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
