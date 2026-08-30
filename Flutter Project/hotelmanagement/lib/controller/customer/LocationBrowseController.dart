import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/LocationService.dart';
import '../../model/Location.dart' as model;
import '../../model/Hotel.dart';
import '../shared/HotelCardController.dart';
import 'package:go_router/go_router.dart';

class LocationBrowseController extends StatefulWidget {
  const LocationBrowseController({super.key});

  @override
  State<LocationBrowseController> createState() => _LocationBrowseControllerState();
}

class _LocationBrowseControllerState extends State<LocationBrowseController> {
  model.Location? _selectedDivision;
  model.Location? _selectedDistrict;
  model.Location? _selectedUpazila;
  List<Hotel> _hotels = [];
  bool _isSearchingHotels = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationService>().fetchDivisions();
    });
  }

  Future<void> _searchHotels() async {
    if (_selectedUpazila == null && _selectedDistrict == null && _selectedDivision == null) return;
    
    setState(() => _isSearchingHotels = true);
    String type = 'division';
    String name = _selectedDivision!.name;
    
    if (_selectedUpazila != null) {
      type = 'upazila';
      name = _selectedUpazila!.name;
    } else if (_selectedDistrict != null) {
      type = 'district';
      name = _selectedDistrict!.name;
    }

    final results = await context.read<LocationService>().fetchHotelsByLocation(type, name);
    setState(() {
      _hotels = results;
      _isSearchingHotels = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locationService = context.watch<LocationService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Browse by Location')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    DropdownButtonFormField<model.Location>(
                      initialValue: _selectedDivision,
                      hint: const Text('Select Division'),
                      items: locationService.divisions.map((d) => DropdownMenuItem(value: d, child: Text(d.name))).toList(),
                      onChanged: (v) {
                        setState(() {
                          _selectedDivision = v;
                          _selectedDistrict = null;
                          _selectedUpazila = null;
                          _hotels = [];
                        });
                        locationService.fetchDistricts(v!.id);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<model.Location>(
                      initialValue: _selectedDistrict,
                      hint: const Text('Select District'),
                      items: locationService.districts.map((d) => DropdownMenuItem(value: d, child: Text(d.name))).toList(),
                      onChanged: _selectedDivision == null ? null : (v) {
                        setState(() {
                          _selectedDistrict = v;
                          _selectedUpazila = null;
                          _hotels = [];
                        });
                        locationService.fetchUpazilas(v!.id);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<model.Location>(
                      initialValue: _selectedUpazila,
                      hint: const Text('Select Upazila'),
                      items: locationService.upazilas.map((u) => DropdownMenuItem(value: u, child: Text(u.name))).toList(),
                      onChanged: _selectedDistrict == null ? null : (v) {
                        setState(() {
                          _selectedUpazila = v;
                          _hotels = [];
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _selectedDivision == null ? null : _searchHotels,
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 45)),
                      child: const Text('Search Hotels'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _isSearchingHotels
                ? const Center(child: CircularProgressIndicator())
                : _hotels.isEmpty
                    ? const Center(child: Text('No hotels found in this location.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _hotels.length,
                        itemBuilder: (context, index) {
                          final hotel = _hotels[index];
                          return HotelCardController(
                            hotel: hotel,
                            onTap: () => context.push('/hotel/${hotel.id}'),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
