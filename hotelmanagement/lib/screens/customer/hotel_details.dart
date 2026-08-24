import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/hotel_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/api/dio_client.dart';
import '../../providers/facility_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/food_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';

class HotelDetailsScreen extends StatefulWidget {
  final int hotelId;
  const HotelDetailsScreen({super.key, required this.hotelId});

  @override
  State<HotelDetailsScreen> createState() => _HotelDetailsScreenState();
}

class _HotelDetailsScreenState extends State<HotelDetailsScreen> {
  Map<String, dynamic>? _hotelDetails;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelProvider>().fetchHotelDetails(widget.hotelId);
      context.read<FacilityProvider>().fetchHotelFacilities(widget.hotelId);
      context.read<GalleryProvider>().fetchHotelGallery(widget.hotelId);
      context.read<FoodProvider>().fetchHotelMenu(widget.hotelId);
      _loadHotelDetails();
    });
  }

  Future<void> _loadHotelDetails() async {
    try {
      // Public endpoint: GET /api/hotel-details/hotel/{hotelId}
      final response = await DioClient().get('${ApiEndpoints.apiPrefix}/hotel-details/hotel/${widget.hotelId}');
      if (!mounted) return;
      setState(() => _hotelDetails = response.data as Map<String, dynamic>?);
    } catch (e) {
      // Details are optional enrichment — silently skip on failure
    }
  }

  Widget? _buildPoliciesSection() {
    final d = _hotelDetails;
    if (d == null) return null;
    String? v(String key) {
      final value = d[key];
      return (value == null || value.toString().trim().isEmpty) ? null : value.toString();
    }

    final rows = <Widget>[];
    void addRow(String label, String? value) {
      if (value != null) {
        rows.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 130, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
              Expanded(child: Text(value)),
            ],
          ),
        ));
      }
    }

    addRow('Check-in', v('checkInTime'));
    addRow('Check-out', v('checkOutTime'));
    addRow('Cancellation', v('cancellationPolicy'));
    addRow('Pet policy', v('petPolicy'));
    addRow('Smoking', v('smokingPolicy'));
    addRow('Children', v('childPolicy'));
    addRow('Languages', v('languages'));
    addRow('Nearby', v('nearbyAttractions'));
    addRow('Contact', v('contactPhone'));

    if (rows.isEmpty) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hotel Policies',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...rows,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelProvider>();
    final hotel = hotelProvider.selectedHotel;

    if (hotelProvider.isLoading || hotel == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            actions: [
              Consumer2<AuthProvider, WishlistProvider>(
                builder: (context, auth, wishlist, child) {
                  final isSaved = wishlist.wishlist.any((w) => w.hotel.id == widget.hotelId);
                  return IconButton(
                    icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border, color: isSaved ? Colors.red : Colors.white),
                    onPressed: () {
                      if (auth.isAuthenticated) {
                        wishlist.toggleWishlist(widget.hotelId, auth.user!.id);
                      }
                    },
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(hotel.name),
              background: CachedNetworkImage(
                imageUrl: ApiEndpoints.getImageUrl(hotel.mainImageUrl ?? ''),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overview',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(hotel.description ?? 'No description available.'),
                    const SizedBox(height: 24),
                    _buildGallerySection(context),
                    const SizedBox(height: 24),
                    _buildFacilitySection(context),
                    const SizedBox(height: 24),
                    ...[
                      if (_buildPoliciesSection() != null) ...[
                        _buildPoliciesSection()!,
                        const SizedBox(height: 24),
                      ],
                    ],
                    Text(
                      'Available Rooms',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...hotelProvider.rooms.map((room) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.room),
                        title: Text('Room ${room.roomNumber} - ${room.type.name}'),
                        subtitle: Text('Price: BDT ${room.pricePerNight}'),
                        trailing: ElevatedButton(
                          onPressed: () {
                            context.push('/booking-checkout', extra: {
                              'hotel': hotel,
                              'room': room,
                            });
                          },
                          child: const Text('Book'),
                        ),
                      ),
                    )).toList(),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildGallerySection(BuildContext context) {
    final galleryProvider = context.watch<GalleryProvider>();
    if (galleryProvider.hotelGallery.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gallery', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: galleryProvider.hotelGallery.length,
            itemBuilder: (context, index) {
              final item = galleryProvider.hotelGallery[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: ApiEndpoints.getImageUrl(item.imageUrl),
                    width: 200, fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFacilitySection(BuildContext context) {
    final facilityProvider = context.watch<FacilityProvider>();
    if (facilityProvider.hotelFacilities.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Amenities', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: facilityProvider.hotelFacilities.map((f) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 16),
              const SizedBox(width: 4),
              Text(f.name),
            ],
          )).toList(),
        ),
      ],
    );
  }
}
