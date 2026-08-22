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
                    return HotelCard(
                      hotel: hotel,
                      onTap: () {
                        // Navigate to room management for this hotel
                        context.push('/owner/hotel-rooms', extra: hotel);
                      },
                    );
                  },
                ),
    );
  }
}
