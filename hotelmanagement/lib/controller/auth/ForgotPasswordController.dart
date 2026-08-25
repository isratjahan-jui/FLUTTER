import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';

class ForgotPasswordController extends StatefulWidget {
  const ForgotPasswordController({super.key});

  @override
  State<ForgotPasswordController> createState() => _ForgotPasswordControllerState();
}

class _ForgotPasswordControllerState extends State<ForgotPasswordController> {
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _emailSent = false;

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            if (!_emailSent) ...[
              const Text('Enter your email to receive a reset token.'),
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final success = await authService.forgotPassword(_emailController.text);
                  if (success) setState(() => _emailSent = true);
                },
                child: const Text('Send Reset Link'),
              ),
            ] else ...[
              const Text('Check your email for the reset token.'),
              TextField(controller: _tokenController, decoration: const InputDecoration(labelText: 'Reset Token')),
              TextField(controller: _newPasswordController, decoration: const InputDecoration(labelText: 'New Password'), obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final success = await authService.resetPassword(_tokenController.text, _newPasswordController.text);
                  if (!context.mounted) return;
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset successful!')));
                  }
                },
                child: const Text('Reset Password'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
