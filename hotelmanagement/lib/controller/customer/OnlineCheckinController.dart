import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../../service/BookingService.dart';

class OnlineCheckinController extends StatefulWidget {
  final int bookingId;
  const OnlineCheckinController({super.key, required this.bookingId});

  @override
  State<OnlineCheckinController> createState() => _OnlineCheckinControllerState();
}

class _OnlineCheckinControllerState extends State<OnlineCheckinController> {
  File? _nidFront;
  File? _nidBack;
  bool _isSubmitting = false;

  Future<void> _pickImage(bool front) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        if (front) {
          _nidFront = File(picked.path);
        } else {
          _nidBack = File(picked.path);
        }
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (_nidFront == null || _nidBack == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please upload both sides of your ID')));
      return;
    }

    setState(() => _isSubmitting = true);
    final bookingService = context.read<BookingService>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final f1 = await MultipartFile.fromFile(_nidFront!.path, filename: 'nid_front.jpg');
    final f2 = await MultipartFile.fromFile(_nidBack!.path, filename: 'nid_back.jpg');

    if (!mounted) return;

    final formData = FormData.fromMap({
      'nidFront': f1,
      'nidBack': f2,
    });

    final success = await bookingService.onlineCheckin(widget.bookingId, formData);
    
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Check-in submitted successfully!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Online Check-in')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Upload your NID/ID Card to speed up your check-in process.', textAlign: TextAlign.center),
            const SizedBox(height: 30),
            _buildPicker('NID Front', _nidFront, () => _pickImage(true)),
            const SizedBox(height: 20),
            _buildPicker('NID Back', _nidBack, () => _pickImage(false)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isSubmitting ? const CircularProgressIndicator(color: Colors.white) : const Text('Submit Check-in'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPicker(String label, File? image, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey[300]!)),
            child: image != null ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(image, fit: BoxFit.cover)) : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}
