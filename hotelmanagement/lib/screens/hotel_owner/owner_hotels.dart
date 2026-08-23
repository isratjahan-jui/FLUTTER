import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/owner_provider.dart';
import '../../widgets/hotel_card.dart';
import 'package:go_router/go_router.dart';

class OwnerHotelsScreen extends StatefulWidget {
  const OwnerHotelsScreen({super.key});

  @override
  State<OwnerHotelsScreen> createState() => _OwnerHotelsScreenState();
}

class _OwnerHotelsScreenState extends State<OwnerHotelsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ownerId = context.read<AuthProvider>().user?.ownerId;
      if (ownerId != null) {
        context.read<OwnerProvider>().fetchOwnerHotels(ownerId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Hotels'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/owner/add-hotel'),
          ),
        ],
      ),
      body: ownerProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ownerProvider.ownerHotels.isEmpty
              ? const Center(child: Text('No hotels found. Add your first hotel!'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ownerProvider.ownerHotels.length,
                  itemBuilder: (context, index) {
                    final hotel = ownerProvider.ownerHotels[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          HotelCard(
                            hotel: hotel,
                            onTap: () => context.push('/owner/hotel-rooms', extra: hotel),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: const Text('Edit'),
                                  onPressed: () {
                                    // Navigate to edit hotel
                                  },
                                ),
                                TextButton.icon(
                                  icon: const Icon(Icons.event_available, size: 18),
                                  label: const Text('Availability'),
                                  onPressed: () => context.push('/owner/manage-room-availability/${hotel.id}'),
                                ),
                                TextButton.icon(
                                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                  label: const Text('Delete', style: TextStyle(color: Colors.red)),
                                  onPressed: () => ownerProvider.deleteHotel(hotel.id),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Wrap(
                              spacing: 10,
                              children: [
                                ActionChip(label: const Text('Gallery'), onPressed: () => context.push('/owner/manage-gallery/${hotel.id}')),
                                ActionChip(label: const Text('Facilities'), onPressed: () => context.push('/owner/manage-facilities/${hotel.id}')),
                                ActionChip(label: const Text('Food Menu'), onPressed: () => context.push('/owner/manage-food/${hotel.id}')),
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
}
