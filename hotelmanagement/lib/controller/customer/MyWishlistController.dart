import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/WishlistService.dart';
import '../shared/HotelCardController.dart';
import 'package:go_router/go_router.dart';

class MyWishlistController extends StatefulWidget {
  const MyWishlistController({super.key});

  @override
  State<MyWishlistController> createState() => _MyWishlistControllerState();
}

class _MyWishlistControllerState extends State<MyWishlistController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthService>().user?.id;
      if (userId != null) {
        context.read<WishlistService>().fetchWishlist(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = context.watch<WishlistService>();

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
                    return HotelCardController(
                      hotel: item.hotel,
                      onTap: () => context.push('/hotel/${item.hotel.id}'),
                    );
                  },
                ),
    );
  }
}
