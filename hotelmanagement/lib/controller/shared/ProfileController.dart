import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../service/AuthService.dart';

class ProfileController extends StatefulWidget {
  const ProfileController({super.key});

  @override
  State<ProfileController> createState() => _ProfileControllerState();
}

class _ProfileControllerState extends State<ProfileController> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthService>().user;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phone ?? '';
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.user;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: _image != null ? FileImage(_image!) : null,
                child: _image == null ? const Icon(Icons.person, size: 60) : null,
              ),
            ),
            const SizedBox(height: 20),
            Text(user?.email ?? '', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 15),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
            const SizedBox(height: 40),
            authService.isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () async {
                      final success = await authService.updateProfile(_nameController.text, _phoneController.text, _image);
                      if (!context.mounted) return;
                      if (success) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated!')));
                    },
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Update Profile'),
                  ),
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),
            const Text('Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _buildChangePasswordSection(authService),
          ],
        ),
      ),
    );
  }

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  Widget _buildChangePasswordSection(AuthService auth) {
    return Column(
      children: [
        TextField(
          controller: _oldPasswordController,
          decoration: const InputDecoration(labelText: 'Current Password'),
          obscureText: true,
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _newPasswordController,
          decoration: const InputDecoration(labelText: 'New Password'),
          obscureText: true,
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () async {
            if (_oldPasswordController.text.isEmpty || _newPasswordController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
              return;
            }
            final success = await auth.changePassword(_oldPasswordController.text, _newPasswordController.text);
            if (success && mounted) {
              _oldPasswordController.clear();
              _newPasswordController.clear();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully!')));
            } else if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to change password')));
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
          child: const Text('Change Password'),
        ),
      ],
    );
  }
}
