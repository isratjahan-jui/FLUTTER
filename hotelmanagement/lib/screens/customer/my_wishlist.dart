import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/hotel_card.dart';
import 'package:go_router/go_router.dart';

class MyWishlistScreen extends StatefulWidget {
  const MyWishlistScreen({super.key});

  @override
  State<MyWishlistScreen> createState() => _MyWishlistScreenState();
}

class _MyWishlistScreenState extends State<MyWishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<WishlistProvider>().fetchWishlist(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = context.watch<WishlistProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist')),
      body: wishlistProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : wishlistProvider.wishlist.isEmpty
              ? const Center(child: Text('Your wishlist is empty.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: wishlistProvider.wishlist.length,
                  itemBuilder: (context, index) {
                    final item = wishlistProvider.wishlist[index];
                    return HotelCard(
                      hotel: item.hotel,
                      onTap: () => context.push('/hotel/${item.hotel.id}'),
                    );
                  },
                ),
    );
  }
}
