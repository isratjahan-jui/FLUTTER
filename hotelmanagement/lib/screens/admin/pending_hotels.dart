import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/hotel_card.dart';

class PendingHotelsScreen extends StatefulWidget {
  const PendingHotelsScreen({super.key});

  @override
  State<PendingHotelsScreen> createState() => _PendingHotelsScreenState();
}

class _PendingHotelsScreenState extends State<PendingHotelsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchPendingHotels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Hotel Approvals')),
      body: adminProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminProvider.pendingHotels.isEmpty
              ? const Center(child: Text('No hotels awaiting approval.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: adminProvider.pendingHotels.length,
                  itemBuilder: (context, index) {
                    final hotel = adminProvider.pendingHotels[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          HotelCard(hotel: hotel, onTap: () {}), // Using existing widget
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => adminProvider.rejectHotel(hotel.id),
                                  child: const Text('Reject', style: TextStyle(color: Colors.red)),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () => adminProvider.approveHotel(hotel.id),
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
