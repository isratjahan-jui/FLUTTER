import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/ExtraServiceService.dart';

class ManageExtraServicesController extends StatefulWidget {
  final int hotelId;
  const ManageExtraServicesController({super.key, required this.hotelId});

  @override
  State<ManageExtraServicesController> createState() => _ManageExtraServicesControllerState();
}

class _ManageExtraServicesControllerState extends State<ManageExtraServicesController> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExtraServiceService>().fetchHotelCatalog(widget.hotelId);
    });
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Service to Catalog'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Service Name (e.g. Laundry)')),
            TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await context.read<ExtraServiceService>().addServiceToCatalog(
                name: _nameController.text,
                price: double.parse(_priceController.text),
                description: _descController.text,
                hotelId: widget.hotelId,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceProvider = context.watch<ExtraServiceService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Extra Services Catalog')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: serviceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: serviceProvider.hotelCatalog.length,
              itemBuilder: (context, index) {
                final service = serviceProvider.hotelCatalog[index];
                return ListTile(
                  leading: const Icon(Icons.stars),
                  title: Text(service.name),
                  subtitle: Text(service.description ?? ''),
                  trailing: Text('BDT ${service.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
    );
  }
}
