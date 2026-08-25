import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/HotelService.dart';
import '../../service/OwnerService.dart';
import '../../model/Room.dart';

class ManageRoomAvailabilityController extends StatefulWidget {
  final int hotelId;
  const ManageRoomAvailabilityController({super.key, required this.hotelId});

  @override
  State<ManageRoomAvailabilityController> createState() => _ManageRoomAvailabilityControllerState();
}

class _ManageRoomAvailabilityControllerState extends State<ManageRoomAvailabilityController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotelService>().fetchRoomsByHotel(widget.hotelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelService>();
    final ownerProvider = context.watch<OwnerService>();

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
