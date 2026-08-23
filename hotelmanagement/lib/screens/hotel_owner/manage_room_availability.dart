import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/hotel_provider.dart';
import '../../providers/owner_provider.dart';
import '../../models/room_models.dart';

class ManageRoomAvailabilityScreen extends StatefulWidget {
  final int hotelId;
  const ManageRoomAvailabilityScreen({super.key, required this.hotelId});

  @override
  State<ManageRoomAvailabilityScreen> createState() => _ManageRoomAvailabilityScreenState();
}

class _ManageRoomAvailabilityScreenState extends State<ManageRoomAvailabilityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelProvider>().fetchRoomsByHotel(widget.hotelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelProvider>();
    final ownerProvider = context.watch<OwnerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Room Availability')),
      body: hotelProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: hotelProvider.rooms.length,
              itemBuilder: (context, index) {
                final room = hotelProvider.rooms[index];
                final bool isAvailable = room.status == RoomStatus.AVAILABLE;
                
                return ListTile(
                  title: Text('Room ${room.roomNumber} (${room.type.name})'),
                  subtitle: Text('Current Status: ${room.status.name}'),
                  trailing: Switch(
                    value: isAvailable,
                    onChanged: (val) async {
                      final success = await ownerProvider.toggleRoomAvailability(room.id, val);
                      if (success) {
                        hotelProvider.fetchRoomsByHotel(widget.hotelId);
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
