import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/FacilityService.dart';

class ManageFacilitiesController extends StatefulWidget {
  final int hotelId;
  const ManageFacilitiesController({super.key, required this.hotelId});

  @override
  State<ManageFacilitiesController> createState() => _ManageFacilitiesControllerState();
}

class _ManageFacilitiesControllerState extends State<ManageFacilitiesController> {
  final List<String> _commonFacilities = [
    'WiFi', 'Swimming Pool', 'Parking', 'Gym', 'Restaurant',
    'Air Conditioning', 'Room Service', 'Spa', 'Laundry'
  ];

  final Set<String> _selected = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<FacilityService>().fetchHotelFacilities(widget.hotelId);
      if (!mounted) return;
      // Pre-select whatever is already saved on the server
      setState(() {
        for (final f in context.read<FacilityService>().hotelFacilities) {
          _selected.add(f.name);
        }
      });
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final success = await context.read<FacilityService>().saveSelection(widget.hotelId, _selected.toList());
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Amenities saved' : (context.read<FacilityService>().error ?? 'Failed to save'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final facilityProvider = context.watch<FacilityService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Amenities')),
      body: facilityProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
                        return FilterChip(
                          label: Text(name),
                          selected: _selected.contains(name),
                          onSelected: (bool selected) {
                            setState(() {
                              selected ? _selected.add(name) : _selected.remove(name);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Save Selection'),
                  )
                ],
              ),
            ),
    );
  }
}
