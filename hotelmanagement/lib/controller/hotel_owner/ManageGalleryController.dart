import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../service/GalleryService.dart';
import '../../config/ApiEndpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ManageGalleryController extends StatefulWidget {
  final int hotelId;
  const ManageGalleryController({super.key, required this.hotelId});

  @override
  State<ManageGalleryController> createState() => _ManageGalleryControllerState();
}

class _ManageGalleryControllerState extends State<ManageGalleryController> {
  String _selectedCategory = 'Exterior';
  final List<String> _categories = ['Exterior', 'Room', 'Restaurant', 'Pool', 'Lobby'];
  final List<File> _pickedImages = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GalleryService>().fetchHotelGallery(widget.hotelId);
    });
  }

  Future<void> _pickImages() async {
    final pickedFiles = await ImagePicker().pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _pickedImages.addAll(pickedFiles.map((file) => File(file.path)));
      });
    }
  }

  Future<void> _handleUpload() async {
    if (_pickedImages.isEmpty) return;
    final galleryService = context.read<GalleryService>();
    final messenger = ScaffoldMessenger.of(context);
    
    final success = await galleryService.uploadMultipleImages(
      widget.hotelId,
      _pickedImages,
      _selectedCategory,
    );
    if (success) {
      if (!mounted) return;
      setState(() => _pickedImages.clear());
      messenger.showSnackBar(const SnackBar(content: Text('Gallery updated!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final galleryProvider = context.watch<GalleryService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Gallery')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Pick'),
                ),
              ],
            ),
          ),
          if (_pickedImages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ElevatedButton(
                onPressed: galleryProvider.isLoading ? null : _handleUpload,
                child: Text('Upload ${_pickedImages.length} images to $_selectedCategory'),
              ),
            ),
          Expanded(
            child: galleryProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: galleryProvider.hotelGallery.length,
                    itemBuilder: (context, index) {
                      final item = galleryProvider.hotelGallery[index];
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: ApiEndpoints.getImageUrl(item.imageUrl),
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 0, right: 0,
                            child: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => galleryProvider.deleteImage(item.id, widget.hotelId),
                            ),
                          ),
                          Positioned(
                            bottom: 0, left: 0, right: 0,
                            child: Container(
                              color: Colors.black54,
                              child: Text(item.category ?? '', 
                                  style: const TextStyle(color: Colors.white, fontSize: 10),
                                  textAlign: TextAlign.center),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
