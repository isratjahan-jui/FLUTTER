import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../models/hotel_models.dart';
import '../../models/room_models.dart';
import '../../providers/food_provider.dart';
import '../../providers/extra_service_provider.dart';
import '../../providers/coupon_provider.dart';
import '../../providers/deals_provider.dart';
import 'package:go_router/go_router.dart';

class BookingCheckoutScreen extends StatefulWidget {
  final Hotel hotel;
  final Room room;

  const BookingCheckoutScreen({super.key, required this.hotel, required this.room});

  @override
  State<BookingCheckoutScreen> createState() => _BookingCheckoutScreenState();
}

class _BookingCheckoutScreenState extends State<BookingCheckoutScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  final List<int> _selectedFoodIds = [];
  final List<int> _selectedServiceIds = [];
  final _couponController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodProvider>().fetchHotelMenu(widget.hotel.id);
      context.read<ExtraServiceProvider>().fetchHotelCatalog(widget.hotel.id);
      context.read<DealsProvider>().fetchHotelDeals(widget.hotel.id);
      context.read<CouponProvider>().clearCoupon();
    });
  }

  Future<void> _handleBooking() async {
    if (_rangeStart == null || _rangeEnd == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select check-in and check-out dates')));
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();

    final bookingId = await bookingProvider.createBooking(
      customerId: authProvider.user!.id,
      hotelId: widget.hotel.id,
      checkIn: _rangeStart!,
      checkOut: _rangeEnd!,
      roomIds: [widget.room.id],
    );

    if (!context.mounted) return;
    if (bookingId != null) {
      // Add Food Items
      if (_selectedFoodIds.isNotEmpty) {
        await context.read<FoodProvider>().addFoodToBooking(bookingId, _selectedFoodIds);
        if (!context.mounted) return;
      }
      // Add Extra Services
      for (var serviceId in _selectedServiceIds) {
        await context.read<ExtraServiceProvider>().addServiceToBooking(bookingId, serviceId);
        if (!context.mounted) return;
      }

      // Initiate Payment
      final paymentUrl = await bookingProvider.initiatePayment(bookingId);
      if (!context.mounted) return;
      if (paymentUrl != null) {
        context.push('/payment-gateway', extra: paymentUrl);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(bookingProvider.error ?? 'Booking failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hotel: ${widget.hotel.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Room: ${widget.room.roomNumber} (${widget.room.type.name})'),
            const SizedBox(height: 20),
            const Text('Select Dates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              rangeStartDay: _rangeStart,
              rangeEndDay: _rangeEnd,
              rangeSelectionMode: RangeSelectionMode.toggledOn,
              onRangeSelected: (start, end, focusedDay) {
                setState(() {
                  _rangeStart = start;
                  _rangeEnd = end;
                  _focusedDay = focusedDay;
                });
              },
            ),
            const SizedBox(height: 20),
            _buildFoodSection(context),
            const SizedBox(height: 20),
            _buildServiceSection(context),
            const SizedBox(height: 20),
            _buildCouponSection(context),
            const SizedBox(height: 20),
            if (_rangeStart != null && _rangeEnd != null) ...[
              Text('Check-in: ${_rangeStart!.toLocal().toString().split(' ')[0]}'),
              Text('Check-out: ${_rangeEnd!.toLocal().toString().split(' ')[0]}'),
              const Divider(),
              _buildPriceBreakdown(context),
            ],
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: bookingProvider.isLoading ? null : _handleBooking,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: bookingProvider.isLoading 
                    ? const CircularProgressIndicator() 
                    : const Text('Confirm & Pay'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponSection(BuildContext context) {
    final couponProvider = context.watch<CouponProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Apply Coupon', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _couponController,
                decoration: InputDecoration(
                  hintText: 'Enter code',
                  errorText: couponProvider.error,
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () => couponProvider.validateCoupon(_couponController.text, widget.hotel.id),
              child: const Text('Apply'),
            ),
          ],
        ),
        if (couponProvider.appliedCoupon != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text('Coupon Applied: ${couponProvider.appliedCoupon!.code}', style: const TextStyle(color: Colors.green)),
          ),
      ],
    );
  }

  Widget _buildPriceBreakdown(BuildContext context) {
    final couponProvider = context.watch<CouponProvider>();
    final dealsProvider = context.watch<DealsProvider>();
    
    final days = _rangeEnd!.difference(_rangeStart!).inDays;
    final baseTotal = widget.room.pricePerNight * (days > 0 ? days : 1);
    
    // 1. Calculate Deal Discount
    double dealDiscount = 0;
    if (dealsProvider.deals.isNotEmpty) {
      // Pick best deal (highest discount)
      dealDiscount = dealsProvider.deals.map((d) => d.calculateDiscount(baseTotal)).reduce((a, b) => a > b ? a : b);
    }

    // 2. Calculate Coupon Discount (on top of deal or base?) Usually on base or remainder.
    double couponDiscount = 0;
    if (couponProvider.appliedCoupon != null) {
      couponDiscount = couponProvider.appliedCoupon!.calculateDiscount(baseTotal - dealDiscount);
    }

    final total = baseTotal - dealDiscount - couponDiscount;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [const Text('Base Price:'), Text('BDT $baseTotal')],
        ),
        if (dealDiscount > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Deal Discount:', style: TextStyle(color: Colors.green)),
              Text('- BDT $dealDiscount', style: const TextStyle(color: Colors.green)),
            ],
          ),
        if (couponDiscount > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Coupon Discount:', style: TextStyle(color: Colors.red)),
              Text('- BDT $couponDiscount', style: const TextStyle(color: Colors.red)),
            ],
          ),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('BDT $total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
          ],
        ),
      ],
    );
  }

  Widget _buildFoodSection(BuildContext context) {
    final foodProvider = context.watch<FoodProvider>();
    if (foodProvider.hotelMenu.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add Food Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ...foodProvider.hotelMenu.map((item) => CheckboxListTile(
          title: Text(item.name),
          subtitle: Text('BDT ${item.price}'),
          value: _selectedFoodIds.contains(item.id),
          onChanged: (bool? value) {
            setState(() {
              if (value!) {
                _selectedFoodIds.add(item.id);
              } else {
                _selectedFoodIds.remove(item.id);
              }
            });
          },
        )),
      ],
    );
  }

  Widget _buildServiceSection(BuildContext context) {
    final serviceProvider = context.watch<ExtraServiceProvider>();
    if (serviceProvider.hotelCatalog.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Extra Services', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ...serviceProvider.hotelCatalog.map((service) => CheckboxListTile(
          title: Text(service.name),
          subtitle: Text('BDT ${service.price}'),
          value: _selectedServiceIds.contains(service.id),
          onChanged: (bool? value) {
            setState(() {
              if (value!) {
                _selectedServiceIds.add(service.id);
              } else {
                _selectedServiceIds.remove(service.id);
              }
            });
          },
        )),
      ],
    );
  }
}
