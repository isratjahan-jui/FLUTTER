import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AdminService.dart';
import '../shared/HotelCardController.dart';

class PendingHotelsController extends StatefulWidget {
  const PendingHotelsController({super.key});

  @override
  State<PendingHotelsController> createState() => _PendingHotelsControllerState();
}

class _PendingHotelsControllerState extends State<PendingHotelsController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminService>().fetchPendingHotels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminService = context.watch<AdminService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Hotel Approvals')),
      body: adminService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminService.pendingHotels.isEmpty
              ? const Center(child: Text('No hotels awaiting approval.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: adminService.pendingHotels.length,
                  itemBuilder: (context, index) {
                    final hotel = adminService.pendingHotels[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          HotelCardController(hotel: hotel, onTap: () {}), // Updated to HotelCardController
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => adminService.rejectHotel(hotel.id),
                                  child: const Text('Reject', style: TextStyle(color: Colors.red)),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () => adminService.approveHotel(hotel.id),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                  child: const Text('Approve'),
                                ),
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
