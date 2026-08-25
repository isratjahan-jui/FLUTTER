import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../service/AuthService.dart';
import '../../model/User.dart';

class SplashController extends StatefulWidget {
  const SplashController({super.key});

  @override
  State<SplashController> createState() => _SplashControllerState();
}

class _SplashControllerState extends State<SplashController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAuth());
  }

  Future<void> _checkAuth() async {
    final authService = context.read<AuthService>();
    await authService.checkLoginStatus();

    if (mounted) {
      if (authService.isAuthenticated) {
        final role = authService.user?.role;
        if (role == UserRole.ADMIN) {
          context.go('/admin');
        } else if (role == UserRole.HOTEL_OWNER) {
          context.go('/owner');
        } else {
          context.go('/customer');
        }
      } else {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hotel, size: 100, color: Colors.blue),
            SizedBox(height: 20),
            Text(
              'MultiHotel Management',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
