import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';

class EmailVerifyController extends StatefulWidget {
  const EmailVerifyController({super.key});

  @override
  State<EmailVerifyController> createState() => _EmailVerifyControllerState();
}

class _EmailVerifyControllerState extends State<EmailVerifyController> {
  final _tokenController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text('Enter the verification token sent to your email address.'),
            const SizedBox(height: 20),
            TextField(
              controller: _tokenController,
              decoration: const InputDecoration(labelText: 'Verification Token'),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                final success = await authService.verifyEmail(_tokenController.text);
                if (!context.mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email verified! Please login.')));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Verify'),
            ),
          ],
        ),
      ),
    );
  }
}
