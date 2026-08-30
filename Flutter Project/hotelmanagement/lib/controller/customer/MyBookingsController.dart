import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../config/AppColors.dart';
import '../../model/Booking.dart';
import '../../service/AuthService.dart';
import '../../service/BookingService.dart';

class MyBookingsController extends StatefulWidget {
  const MyBookingsController({super.key});

  @override
  State<MyBookingsController> createState() => _MyBookingsControllerState();
}

class _MyBookingsControllerState extends State<MyBookingsController> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    final auth = context.read<AuthService>();
    if (auth.user != null) {
      await context.read<BookingService>().fetchCustomerBookings(auth.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingService>();
    final allBookings = bookingProvider.customerBookings;

    final activeBookings = allBookings.where(
      (b) => b.status == BookingStatus.CONFIRMED ||
          b.status == BookingStatus.PENDING ||
          b.status == BookingStatus.CHECKED_IN,
    ).toList();

    final completedBookings = allBookings.where(
      (b) => b.status == BookingStatus.CHECKED_OUT,
    ).toList();

    final cancelledBookings = allBookings.where(
      (b) => b.status == BookingStatus.CANCELLED ||
          b.status == BookingStatus.EXPIRED ||
          b.status == BookingStatus.NO_SHOW,
    ).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Bookings', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          isScrollable: true,
          tabs: [
            Tab(text: 'All (${allBookings.length})'),
            Tab(text: 'Active (${activeBookings.length})'),
            Tab(text: 'Completed (${completedBookings.length})'),
            Tab(text: 'Cancelled (${cancelledBookings.length})'),
          ],
        ),
      ),
      body: bookingProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBookingList(allBookings),
                _buildBookingList(activeBookings, emptyMessage: 'No active or upcoming bookings.'),
                _buildBookingList(completedBookings, emptyMessage: 'No completed stays yet.'),
                _buildBookingList(cancelledBookings, emptyMessage: 'No cancelled bookings.'),
              ],
            ),
    );
  }

  Widget _buildBookingList(List<Booking> bookings, {String emptyMessage = 'No bookings found.'}) {
    if (bookings.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadBookings,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text(
                    emptyMessage,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Browse our top hotels and plan your next trip!',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.search),
                    label: const Text('Find Hotels'),
                    onPressed: () => context.go('/customer'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return _buildBookingCard(booking);
        },
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    final statusColor = _getStatusColor(booking.status);
    final statusText = booking.status.name.replaceAll('_', ' ');

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Hotel name & Status badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.hotelName ?? 'Hotel #${booking.hotelId}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Booking #${booking.id}',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // Date & Room Details
            Row(
              children: [
                Expanded(
                  child: _buildDetailTile(
                    icon: Icons.login_rounded,
                    label: 'Check-In',
                    value: DateFormat('MMM dd, yyyy').format(booking.checkInDate),
                  ),
                ),
                Expanded(
                  child: _buildDetailTile(
                    icon: Icons.logout_rounded,
                    label: 'Check-Out',
                    value: DateFormat('MMM dd, yyyy').format(booking.checkOutDate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildDetailTile(
                    icon: Icons.meeting_room_outlined,
                    label: 'Rooms & Guests',
                    value: '${booking.numberOfRooms} Room(s) • ${booking.totalGuests} Guest(s)',
                  ),
                ),
                Expanded(
                  child: _buildDetailTile(
                    icon: Icons.payments_outlined,
                    label: 'Total Amount',
                    value: 'BDT ${booking.totalAmount.toStringAsFixed(0)}',
                  ),
                ),
              ],
            ),

            if (booking.dueAmount > 0 || (booking.extraCharges != null && booking.extraCharges! > 0)) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (booking.dueAmount > 0)
                      Text(
                        'Due: BDT ${booking.dueAmount.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.deepOrange),
                      ),
                    if (booking.extraCharges != null && booking.extraCharges! > 0)
                      Text(
                        'Extra: BDT ${booking.extraCharges!.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // Action buttons row
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: const Text('Invoice'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  onPressed: () => context.push('/invoice/${booking.id}'),
                ),
                if (booking.status == BookingStatus.PENDING && booking.dueAmount > 0)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.payment, size: 16),
                    label: const Text('Pay Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => context.push('/payment-gateway/${booking.id}'),
                  ),
                if (booking.status == BookingStatus.CONFIRMED)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.app_registration, size: 16),
                    label: const Text('Online Check-in'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => context.push('/online-checkin/${booking.id}'),
                  ),
                if (booking.status == BookingStatus.CHECKED_OUT)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.rate_review, size: 16),
                    label: const Text('Review'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => context.push('/submit-review', extra: {
                      'hotelId': booking.hotelId,
                      'hotelName': booking.hotelName ?? 'Hotel',
                    }),
                  ),
                if (booking.status == BookingStatus.PENDING || booking.status == BookingStatus.CONFIRMED)
                  TextButton(
                    onPressed: () => _confirmCancelBooking(booking.id),
                    child: const Text('Cancel', style: TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                if (booking.status == BookingStatus.CANCELLED || booking.status == BookingStatus.EXPIRED)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _handleRebook(booking),
                    child: const Text('Rebook'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.CONFIRMED:
      case BookingStatus.CHECKED_IN:
        return const Color(0xFF10B981);
      case BookingStatus.PENDING:
        return const Color(0xFFF59E0B);
      case BookingStatus.CHECKED_OUT:
        return const Color(0xFF6366F1);
      case BookingStatus.CANCELLED:
      case BookingStatus.NO_SHOW:
      case BookingStatus.EXPIRED:
        return const Color(0xFFEF4444);
    }
  }

  void _confirmCancelBooking(int bookingId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking? Any refundable deposit will be credited to your wallet according to the hotel policy.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep Booking')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              _handleCancel(bookingId);
            },
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCancel(int bookingId) async {
    final messenger = ScaffoldMessenger.of(context);
    final success = await context.read<BookingService>().cancelBooking(bookingId);
    if (!mounted) return;
    if (success) {
      _loadBookings();
      messenger.showSnackBar(const SnackBar(content: Text('Booking cancelled successfully')));
    } else {
      messenger.showSnackBar(const SnackBar(content: Text('Failed to cancel booking')));
    }
  }

  Future<void> _handleRebook(Booking booking) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(
        start: DateTime.now().add(const Duration(days: 1)),
        end: DateTime.now().add(const Duration(days: 3)),
      ),
      helpText: 'Select New Stay Dates for Rebooking',
    );

    if (range == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final success = await context.read<BookingService>().rebook(
      bookingId: booking.id,
      customerId: booking.customerId,
      checkIn: range.start,
      checkOut: range.end,
    );

    if (!mounted) return;
    if (success) {
      _loadBookings();
      messenger.showSnackBar(const SnackBar(content: Text('Rebooking initiated successfully!')));
    } else {
      messenger.showSnackBar(const SnackBar(content: Text('Failed to rebook this stay')));
    }
  }
}
