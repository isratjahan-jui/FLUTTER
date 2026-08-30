import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/AppColors.dart';
import '../../config/ResponsiveUtil.dart';
import '../../service/AuthService.dart';
import '../../service/HotelService.dart';
import '../../service/BookingService.dart';
import '../../service/WalletService.dart';
import '../../service/WishlistService.dart';
import '../../service/NotificationService.dart';
import '../shared/HotelCardController.dart';
import '../shared/CustomCard.dart';
import '../shared/ProfileController.dart';
import 'MyBookingsController.dart';

class CustomerHomeController extends StatefulWidget {
  const CustomerHomeController({super.key});

  @override
  State<CustomerHomeController> createState() => _CustomerHomeControllerState();
}

class _CustomerHomeControllerState extends State<CustomerHomeController> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final hotelService = context.read<HotelService>();
    await hotelService.fetchApprovedHotels();

    if (!mounted) return;
    final auth = context.read<AuthService>();
    if (auth.isAuthenticated && auth.user != null) {
      final userId = auth.user!.id;
      context.read<BookingService>().fetchCustomerBookings(userId);
      context.read<WalletService>().fetchUserWallet(userId);
      context.read<WishlistService>().fetchWishlist(userId);
      context.read<NotificationService>().subscribeToNotifications(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildDiscovery(context),
      const MyBookingsController(),
      const ProfileController(),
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
    final bookingService = context.watch<BookingService>();
    final walletService = context.watch<WalletService>();
    final wishlistService = context.watch<WishlistService>();
    final auth = context.watch<AuthService>();
    final horizontalPadding = ResponsiveUtil.getHorizontalPadding(context);

    // Find first active/upcoming booking
    final activeBookings = bookingService.customerBookings.where(
      (b) => b.status.name == 'CONFIRMED' || b.status.name == 'PENDING' || b.status.name == 'CHECKED_IN',
    ).toList();
    final upcomingBooking = activeBookings.isNotEmpty ? activeBookings.first : null;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        slivers: [
          _buildHeroHeader(context, auth),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (auth.isAuthenticated) ...[
                    _buildCustomerQuickBar(
                      activeBookingsCount: activeBookings.length,
                      walletBalance: walletService.wallet?.balance ?? 0.0,
                      wishlistCount: wishlistService.wishlist.length,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (upcomingBooking != null) ...[
                    _buildUpcomingStayBanner(upcomingBooking),
                    const SizedBox(height: 20),
                  ],
                  _buildCategoryList(hotelService),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hotelService.searchQuery.isNotEmpty
                            ? 'Search Results'
                            : (hotelService.selectedCategory == 'All' ? 'Popular Destinations' : '${hotelService.selectedCategory} Hotels'),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      if (hotelService.searchQuery.isNotEmpty || hotelService.selectedCategory != 'All')
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            hotelService.searchHotels('');
                            hotelService.setCategory('All');
                          },
                          child: const Text('Reset Filters'),
                        ),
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
                : hotelService.hotels.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.hotel_outlined, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              const Text('No hotels found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text('Try adjusting your search query or filters.', style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  hotelService.searchHotels('');
                                  hotelService.setCategory('All');
                                },
                                child: const Text('View All Hotels'),
                              ),
                            ],
                          ),
                        ),
                      )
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
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context, AuthService auth) {
    final userName = auth.user?.name ?? 'Traveler';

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
                    Text(
                      auth.isAuthenticated ? 'Hello, $userName 👋' : 'Find your next\nadventure',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      auth.isAuthenticated ? 'Where would you like to stay next?' : 'Discover top hotels & resorts',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                    ),
                    const SizedBox(height: 14),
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
          tooltip: 'Support Center',
          onPressed: () => context.push('/support'),
        ),
        Consumer<NotificationService>(
          builder: (context, np, _) => Badge(
            label: Text(np.unreadCount.toString()),
            isLabelVisible: np.unreadCount > 0,
            child: IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
              tooltip: 'Notifications',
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
        controller: _searchController,
        onChanged: (v) => context.read<HotelService>().searchHotels(v),
        decoration: InputDecoration(
          hintText: 'Search hotels, cities, destinations...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    context.read<HotelService>().searchHotels('');
                  },
                ),
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
                tooltip: 'Browse by Division/District',
                onPressed: () => context.push('/location-browse'),
              ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCustomerQuickBar({
    required int activeBookingsCount,
    required double walletBalance,
    required int wishlistCount,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionCard(
            title: 'Bookings',
            subtitle: '$activeBookingsCount active',
            icon: Icons.calendar_today_rounded,
            color: const Color(0xFF6366F1),
            onTap: () => setState(() => _selectedIndex = 1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionCard(
            title: 'My Wallet',
            subtitle: 'BDT ${walletBalance.toStringAsFixed(0)}',
            icon: Icons.account_balance_wallet_rounded,
            color: const Color(0xFF10B981),
            onTap: () => context.push('/my-payments'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionCard(
            title: 'Wishlist',
            subtitle: '$wishlistCount saved',
            icon: Icons.favorite_rounded,
            color: const Color(0xFFEC4899),
            onTap: () => context.push('/wishlist'),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingStayBanner(dynamic booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.primary.withValues(alpha: 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.hotel_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Upcoming Stay',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
                const SizedBox(height: 2),
                Text(
                  booking.hotelName ?? 'Hotel #${booking.hotelId}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Check-in: ${DateFormat('MMM dd, yyyy').format(booking.checkInDate)}',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (booking.status.name == 'CONFIRMED') {
                context.push('/online-checkin/${booking.id}');
              } else {
                setState(() => _selectedIndex = 1);
              }
            },
            child: Text(booking.status.name == 'CONFIRMED' ? 'Check-in' : 'View'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(HotelService hotelService) {
    final categories = [
      {'label': 'All', 'icon': Icons.all_inclusive_rounded},
      {'label': 'Luxury', 'icon': Icons.stars_rounded},
      {'label': 'Budget', 'icon': Icons.savings_rounded},
      {'label': 'Resort', 'icon': Icons.beach_access_rounded},
      {'label': 'Business', 'icon': Icons.business_center_rounded},
      {'label': 'Dhaka', 'icon': Icons.location_city_rounded},
      {'label': 'Coxbazar', 'icon': Icons.waves_rounded},
    ];

    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final label = cat['label'] as String;
          final isSelected = hotelService.selectedCategory.toLowerCase() == label.toLowerCase();

          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(label),
              avatar: Icon(
                cat['icon'] as IconData,
                size: 16,
                color: isSelected ? Colors.white : AppColors.primary,
              ),
              selected: isSelected,
              onSelected: (v) {
                hotelService.setCategory(label);
              },
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
