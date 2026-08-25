import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/HotelService.dart';
import '../shared/HotelCardController.dart';
import 'package:go_router/go_router.dart';
import '../../service/NotificationService.dart';
import 'MyBookingsController.dart';

class CustomerHomeController extends StatefulWidget {
  const CustomerHomeController({super.key});

  @override
  State<CustomerHomeController> createState() => _CustomerHomeControllerState();
}

class _CustomerHomeControllerState extends State<CustomerHomeController> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelService>().fetchApprovedHotels();
      final auth = context.read<AuthService>();
      if (auth.isAuthenticated) {
        context.read<NotificationService>().subscribeToNotifications(auth.user!.id);
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hotelService = context.watch<HotelService>();

    final List<Widget> _pages = [
      _buildHome(hotelService),
      const MyBookingsController(),
      const Center(child: Text('Profile (Coming Soon)')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Find Your Stay' : _selectedIndex == 1 ? 'My Bookings' : 'Profile'),
        actions: [
          Consumer<NotificationService>(
            builder: (context, np, _) => Badge(
              label: Text(np.unreadCount.toString()),
              isLabelVisible: np.unreadCount > 0,
              child: IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () => context.push('/notifications'),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.fact_check_outlined),
            tooltip: 'My Check-in / Check-out',
            onPressed: () => context.push('/my-checkins'),
          ),
          IconButton(
            icon: const Icon(Icons.payments_outlined),
            tooltip: 'Payment History',
            onPressed: () => context.push('/my-payments'),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => context.push('/support'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthService>().logout(),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildHome(HotelService hotelService) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            onChanged: (value) => hotelService.searchHotels(value),
            decoration: InputDecoration(
              hintText: 'Search by hotel name or city...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.map_outlined),
                onPressed: () => context.push('/location-browse'),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ),
        Expanded(
          child: hotelService.isLoading
              ? const Center(child: CircularProgressIndicator())
              : hotelService.error != null
                  ? Center(child: Text(hotelService.error!))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: hotelService.hotels.length,
                      itemBuilder: (context, index) {
                        final hotel = hotelService.hotels[index];
                        return HotelCardController(
                          hotel: hotel,
                          onTap: () => context.push('/hotel/${hotel.id}'),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
