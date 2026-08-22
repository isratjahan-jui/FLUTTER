import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/facility_provider.dart';
import '../../models/hotel_models.dart';

class ManageFacilitiesScreen extends StatefulWidget {
  final int hotelId;
  const ManageFacilitiesScreen({super.key, required this.hotelId});

  @override
  State<ManageFacilitiesScreen> createState() => _ManageFacilitiesScreenState();
}

class _ManageFacilitiesScreenState extends State<ManageFacilitiesScreen> {
  final List<String> _commonFacilities = [
    'WiFi', 'Swimming Pool', 'Parking', 'Gym', 'Restaurant', 
    'Air Conditioning', 'Room Service', 'Spa', 'Laundry'
  ];
  
  List<int> _selectedFacilityIds = []; // This would usually come from a master list in backend

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FacilityProvider>().fetchHotelFacilities(widget.hotelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final facilityProvider = context.watch<FacilityProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Amenities')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Select facilities available at your hotel:', 
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _commonFacilities.map((name) {
                  final isSelected = facilityProvider.hotelFacilities.any((f) => f.name == name);
                  return FilterChip(
                    label: Text(name),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      // Note: In real app, we would use IDs from /api/facilities master list
                      // For now, let's assume we toggle by name if ID isn't known
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Example bulk save logic
                // facilityProvider.bulkSaveFacilities(widget.hotelId, _selectedIds);
              },
              child: const Text('Save Selection'),
            )
          ],
        ),
      ),
    );
  }
}
