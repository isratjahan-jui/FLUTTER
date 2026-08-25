import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../model/Hotel.dart';
import '../../config/ApiEndpoints.dart';
import 'package:provider/provider.dart';
import '../../service/WishlistService.dart';
import '../../service/AuthService.dart';

class HotelCardController extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback onTap;

  const HotelCardController({super.key, required this.hotel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: ApiEndpoints.getImageUrl(hotel.mainImageUrl ?? ''),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[300]),
                  errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Consumer2<AuthService, WishlistService>(
                    builder: (context, auth, wishlist, child) {
                      final isSaved = wishlist.wishlist.any((w) => w.hotel.id == hotel.id);
                      return CircleAvatar(
                        backgroundColor: Colors.white70,
                        child: IconButton(
                          icon: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            color: isSaved ? Colors.red : Colors.grey,
                          ),
                          onPressed: () {
                            if (auth.isAuthenticated) {
                              wishlist.toggleWishlist(hotel.id, auth.user!.id);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Login to save hotels')),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                if (hotel.rating > 4.5) // Example badge logic
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      color: Colors.orange,
                      child: const Text('TOP RATED', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hotel.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          Text(hotel.rating.toString()),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      Text(hotel.city ?? 'Unknown', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
