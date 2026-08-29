import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/OwnerService.dart';
import '../../service/BookingService.dart';
import 'package:intl/intl.dart';

class OwnerBookingsController extends StatefulWidget {
  const OwnerBookingsController({super.key});

  @override
  State<OwnerBookingsController> createState() => _OwnerBookingsControllerState();
}

class _OwnerBookingsControllerState extends State<OwnerBookingsController> {
  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  void _loadBookings() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ownerId = context.read<AuthService>().user?.ownerId;
      if (ownerId != null) {
        context.read<OwnerService>().fetchOwnerBookings(ownerId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerService>();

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
                                if (booking.status.name == 'PENDING' || booking.status.name == 'CONFIRMED')
                                  TextButton(
                                    onPressed: () => _handleNoShow(booking.id),
                                    child: const Text('No Show', style: TextStyle(color: Colors.orange)),
                                  ),
                                // Cancel / Rebook / Express Check-out removed:
                                // backend allows only ADMIN+CUSTOMER for these
                                // (BookingController @PreAuthorize) — owner calls got 403.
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
    final ownerService = context.read<OwnerService>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await ownerService.updateBookingStatus(bookingId, status);
    if (!mounted) return;
    if (success) {
      _loadBookings();
      messenger.showSnackBar(SnackBar(content: Text('Status updated to $status')));
    }
  }

  Future<void> _handleNoShow(int bookingId) async {
    final bookingService = context.read<BookingService>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await bookingService.markNoShow(bookingId);
    if (!mounted) return;
    if (success) {
      _loadBookings();
      messenger.showSnackBar(const SnackBar(content: Text('Marked as No-Show')));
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
              final bookingService = context.read<BookingService>();
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              
              await bookingService.addExtraCharges(bookingId, double.parse(_amountController.text), _noteController.text);
              
              if (!context.mounted) return;
              navigator.pop();
              messenger.showSnackBar(const SnackBar(content: Text('Extra charge added')));
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
