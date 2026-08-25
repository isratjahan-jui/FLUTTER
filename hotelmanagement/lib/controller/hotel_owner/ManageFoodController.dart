import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../service/FoodService.dart';
import '../../config/ApiEndpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ManageFoodController extends StatefulWidget {
  final int hotelId;
  const ManageFoodController({super.key, required this.hotelId});

  @override
  State<ManageFoodController> createState() => _ManageFoodControllerState();
}

class _ManageFoodControllerState extends State<ManageFoodController> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String _selectedCategory = 'Breakfast';
  File? _image;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodService>().fetchHotelMenu(widget.hotelId);
    });
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null) setState(() => _image = File(file.path));
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Menu Item'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                items: ['Breakfast', 'Lunch', 'Dinner', 'Drinks'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(onPressed: _pickImage, child: const Text('Pick Image')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                await context.read<FoodService>().addFoodItem(
                  name: _nameController.text,
                  price: double.parse(_priceController.text),
                  category: _selectedCategory,
                  hotelId: widget.hotelId,
                  image: _image,
                );
                if (!context.mounted) return;
                Navigator.pop(context);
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
    final foodProvider = context.watch<FoodService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Food Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: foodProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: foodProvider.hotelMenu.length,
              itemBuilder: (context, index) {
                final item = foodProvider.hotelMenu[index];
                return ListTile(
                  leading: CachedNetworkImage(
                    imageUrl: ApiEndpoints.getImageUrl(item.imageUrl ?? ''),
                    width: 50, height: 50, fit: BoxFit.cover,
                    errorWidget: (context, url, error) => const Icon(Icons.fastfood),
                  ),
                  title: Text(item.name),
                  subtitle: Text('${item.category} • BDT ${item.price}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => foodProvider.deleteFoodItem(item.id, widget.hotelId),
                  ),
                );
              },
            ),
    );
  }
}
