import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/location_provider.dart';

class ManageLocationsScreen extends StatefulWidget {
  const ManageLocationsScreen({super.key});

  @override
  State<ManageLocationsScreen> createState() => _ManageLocationsScreenState();
}

class _ManageLocationsScreenState extends State<ManageLocationsScreen> {
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  String _selectedType = 'DIVISION';
  int? _parentId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationProvider>().fetchDivisions();
    });
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Location'),
        content: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'City (required)'),
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                items: ['DIVISION', 'DISTRICT', 'UPAZILA', 'PLACE'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setDialogState(() => _selectedType = v!),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              if (_selectedType != 'DIVISION')
                TextField(
                  decoration: const InputDecoration(labelText: 'Parent ID'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => _parentId = int.tryParse(v),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (_nameController.text.trim().isEmpty || _cityController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name and City are required')),
                  );
                  return;
                }
                final success = await context.read<LocationProvider>().addLocation(
                  name: _nameController.text.trim(),
                  city: _cityController.text.trim(),
                  type: _selectedType,
                  parentId: _parentId,
                );
                if (!context.mounted) return;
                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location added!')));
                  await context.read<LocationProvider>().fetchDivisions();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add location')));
                }
              },
              child: const Text('Add'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Locations')),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDialog, child: const Icon(Icons.add)),
      body: ListView.builder(
        itemCount: locationProvider.divisions.length,
        itemBuilder: (context, index) {
          final div = locationProvider.divisions[index];
          return ExpansionTile(
            title: Text(div.name),
            subtitle: const Text('Division'),
            children: [
              // This could be expanded to show nested districts etc.
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Nested Districts & Upazilas can be listed here.'),
              ),
            ],
          );
        },
      ),
    );
  }
}
