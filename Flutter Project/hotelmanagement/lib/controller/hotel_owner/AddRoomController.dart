import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/OwnerService.dart';
import '../../model/Hotel.dart';

class AddRoomController extends StatefulWidget {
  const AddRoomController({super.key});

  @override
  State<AddRoomController> createState() => _AddRoomControllerState();
}

class _AddRoomControllerState extends State<AddRoomController> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberController = TextEditingController();
  final _priceController = TextEditingController();
  final _capacityController = TextEditingController();
  String _selectedType = 'DOUBLE';
  Hotel? _selectedHotel;
  XFile? _image;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _image = pickedFile);
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate() && _selectedHotel != null) {
      final success = await context.read<OwnerService>().addRoom(
            hotelId: _selectedHotel!.id,
            roomNumber: _roomNumberController.text,
            type: _selectedType,
            price: double.parse(_priceController.text),
            capacity: int.parse(_capacityController.text),
            image: _image,
          );

      if (!mounted) return;
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room added successfully!')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Add New Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<Hotel>(
                initialValue: _selectedHotel,
                hint: const Text('Select Hotel'),
                items: ownerProvider.ownerHotels.map((h) {
                  return DropdownMenuItem(value: h, child: Text(h.name));
                }).toList(),
                onChanged: (v) => setState(() => _selectedHotel = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: _image != null
                      ? FutureBuilder<Uint8List>(
                          future: _image!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) return Image.memory(snapshot.data!, fit: BoxFit.cover);
                            return const Center(child: CircularProgressIndicator());
                          },
                        )
                      : const Icon(Icons.add_a_photo, size: 40),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roomNumberController,
                decoration: const InputDecoration(labelText: 'Room Number'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                items: const [
                  DropdownMenuItem(value: 'SINGLE', child: Text('Single')),
                  DropdownMenuItem(value: 'DOUBLE', child: Text('Double')),
                  DropdownMenuItem(value: 'DELUXE', child: Text('Deluxe')),
                  DropdownMenuItem(value: 'SUITE', child: Text('Suite')),
                ],
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price per Night'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(labelText: 'Capacity (Persons)'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              ownerProvider.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _handleSubmit,
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                      child: const Text('Save Room'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
