import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/owner_provider.dart';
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                ElevatedButton(
                                  onPressed: () => _updateStatus(booking.id, 'CHECKED_IN'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                  child: const Text('Check-in'),
                                ),
                                ElevatedButton(
                                  onPressed: () => _updateStatus(booking.id, 'CHECKED_OUT'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                                  child: const Text('Check-out'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                TextButton(
                                  onPressed: () => _updateStatus(booking.id, 'CANCELLED'),
                                  child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                                ),
                                TextButton(
                                  onPressed: () => _updateStatus(booking.id, 'NO_SHOW'),
                                  child: const Text('No Show'),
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
    if (success && mounted) {
      final ownerId = context.read<AuthProvider>().user?.ownerId;
      context.read<OwnerProvider>().fetchOwnerBookings(ownerId!);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $status')));
    }
  }
}
