import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/RouterConfig.dart' as app_router;
import 'service/AuthService.dart';
import 'service/HotelService.dart';
import 'service/BookingService.dart';
import 'service/OwnerService.dart';
import 'service/AdminService.dart';
import 'service/FacilityService.dart';
import 'service/GalleryService.dart';
import 'service/FoodService.dart';
import 'service/ExtraServiceService.dart';
import 'service/WishlistService.dart';
import 'service/DealsService.dart';
import 'service/CouponService.dart';
import 'service/InvoiceService.dart';
import 'service/ReceiptService.dart';
import 'service/WalletService.dart';
import 'service/CommissionService.dart';
import 'service/ReportService.dart';
import 'service/NotificationService.dart';
import 'service/SupportService.dart';
import 'service/LocationService.dart';
import 'service/AuditService.dart';
import 'service/ReviewService.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => HotelService()),
        ChangeNotifierProvider(create: (_) => BookingService()),
        ChangeNotifierProvider(create: (_) => OwnerService()),
        ChangeNotifierProvider(create: (_) => AdminService()),
        ChangeNotifierProvider(create: (_) => FacilityService()),
        ChangeNotifierProvider(create: (_) => GalleryService()),
        ChangeNotifierProvider(create: (_) => FoodService()),
        ChangeNotifierProvider(create: (_) => ExtraServiceService()),
        ChangeNotifierProvider(create: (_) => WishlistService()),
        ChangeNotifierProvider(create: (_) => DealsService()),
        ChangeNotifierProvider(create: (_) => CouponService()),
        ChangeNotifierProvider(create: (_) => InvoiceService()),
        ChangeNotifierProvider(create: (_) => ReceiptService()),
        ChangeNotifierProvider(create: (_) => WalletService()),
        ChangeNotifierProvider(create: (_) => CommissionService()),
        ChangeNotifierProvider(create: (_) => ReportService()),
        ChangeNotifierProvider(create: (_) => NotificationService()),
        ChangeNotifierProvider(create: (_) => SupportService()),
        ChangeNotifierProvider(create: (_) => LocationService()),
        ChangeNotifierProvider(create: (_) => AuditService()),
        ChangeNotifierProvider(create: (_) => ReviewService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MultiHotel Management',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
        ),
      ),
      routerConfig: app_router.AppRouterConfig.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
