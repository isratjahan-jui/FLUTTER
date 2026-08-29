import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/AppColors.dart';
import '../../config/ResponsiveUtil.dart';
import '../../service/AuthService.dart';
import '../../service/HotelService.dart';
import '../../service/NotificationService.dart';
import '../shared/HotelCardController.dart';
import '../shared/CustomCard.dart';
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
    _refresh();
  }

  void _refresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelService>().fetchApprovedHotels();
      final auth = context.read<AuthService>();
      if (auth.isAuthenticated) {
        context.read<NotificationService>().subscribeToNotifications(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildDiscovery(context),
      const MyBookingsController(),
      const Center(child: Text('Profile Settings')),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Explore'),
            BottomNavigationBarItem(icon: Icon(Icons.event_note_outlined), activeIcon: Icon(Icons.event_note), label: 'Bookings'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscovery(BuildContext context) {
    final hotelService = context.watch<HotelService>();
    final horizontalPadding = ResponsiveUtil.getHorizontalPadding(context);

    return CustomScrollView(
      slivers: [
        _buildHeroHeader(context),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCategoryList(),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Popular Destinations',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(onPressed: () {}, child: const Text('View All')),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: hotelService.isLoading
              ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              : SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: ResponsiveUtil.getGridColumnCount(context),
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 24,
                    mainAxisExtent: 320,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final hotel = hotelService.hotels[index];
                      return HotelCardController(
                        hotel: hotel,
                        onTap: () => context.push('/hotel/${hotel.id}'),
                      );
                    },
                    childCount: hotelService.hotels.length,
                  ),
                ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -50, top: -50,
                child: CircleAvatar(radius: 100, backgroundColor: Colors.white.withValues(alpha: 0.05)),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Find your next\nadventure',
                      style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
                    ),
                    const SizedBox(height: 16),
                    _buildSearchBar(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline_rounded, color: Colors.white),
          onPressed: () => context.push('/support'),
        ),
        Consumer<NotificationService>(
          builder: (context, np, _) => Badge(
            label: Text(np.unreadCount.toString()),
            isLabelVisible: np.unreadCount > 0,
            child: IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
              onPressed: () => context.push('/notifications'),
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return CustomCard(
      padding: EdgeInsets.zero,
      borderRadius: 12,
      child: TextField(
        onChanged: (v) => context.read<HotelService>().searchHotels(v),
        decoration: InputDecoration(
          hintText: 'Search hotels, cities...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
          suffixIcon: IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
            onPressed: () => context.push('/location-browse'),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCategoryList() {
    final categories = [
      {'label': 'Luxury', 'icon': Icons.stars_rounded},
      {'label': 'Budget', 'icon': Icons.savings_rounded},
      {'label': 'Resort', 'icon': Icons.beach_access_rounded},
      {'label': 'Business', 'icon': Icons.business_center_rounded},
    ];

    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Text(cat['label'] as String),
              avatar: Icon(cat['icon'] as IconData, size: 16, color: index == 0 ? Colors.white : AppColors.primary),
              selected: index == 0,
              onSelected: (v) {},
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: index == 0 ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }
}
