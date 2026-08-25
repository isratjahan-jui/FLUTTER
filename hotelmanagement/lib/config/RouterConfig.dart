import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../service/AuthService.dart';
import '../model/User.dart';
import '../controller/auth/LoginController.dart';
import '../controller/auth/RegisterController.dart';
import '../controller/shared/SplashController.dart';
import '../controller/customer/CustomerHomeController.dart';
import '../controller/hotel_owner/OwnerDashboardController.dart';
import '../controller/admin/AdminDashboardController.dart';
import '../controller/customer/HotelDetailsController.dart';
import '../controller/customer/BookingCheckoutController.dart';
import '../controller/customer/PaymentGatewayController.dart';
import '../controller/hotel_owner/OwnerHotelsController.dart';
import '../controller/hotel_owner/AddHotelController.dart';
import '../controller/hotel_owner/AddRoomController.dart';
import '../controller/hotel_owner/OwnerBookingsController.dart';
import '../controller/admin/PendingHotelsController.dart';
import '../controller/admin/ReviewModerationController.dart';
import '../controller/admin/UserManagementController.dart';
import '../controller/hotel_owner/ManageFacilitiesController.dart';
import '../controller/hotel_owner/ManageGalleryController.dart';
import '../controller/hotel_owner/ManageFoodController.dart';
import '../controller/hotel_owner/ManageExtraServicesController.dart';
import '../controller/hotel_owner/ManageDealsController.dart';
import '../controller/hotel_owner/ManageCouponsController.dart';
import '../controller/hotel_owner/OwnerWalletController.dart';
import '../controller/hotel_owner/OwnerReportsController.dart';
import '../controller/customer/MyWishlistController.dart';
import '../controller/customer/InvoiceViewerController.dart';
import '../controller/customer/SupportCenterController.dart';
import '../controller/shared/NotificationListController.dart';
import '../controller/shared/TicketDetailsController.dart';
import '../controller/shared/ProfileController.dart';
import '../controller/customer/LocationBrowseController.dart';
import '../controller/customer/OnlineCheckinController.dart';
import '../controller/customer/MyCheckinsController.dart';
import '../controller/customer/MyPaymentsController.dart';
import '../controller/admin/ManageLocationsController.dart';
import '../controller/admin/AuditLogsController.dart';
import '../controller/admin/PlatformReportsController.dart';
import '../controller/admin/AdminFinanceController.dart';
import '../controller/admin/ReceiptLookupController.dart';
import '../controller/admin/AdminBroadcastController.dart';
import '../controller/auth/EmailVerifyController.dart';
import '../controller/customer/SubmitReviewController.dart';
import '../controller/hotel_owner/ManageRoomAvailabilityController.dart';
import '../model/Hotel.dart';
import '../model/Room.dart';

class AppRouterConfig {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authService = context.read<AuthService>();
      final bool isAuthenticated = authService.isAuthenticated;
      final bool isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isAuthenticated && !isLoggingIn && state.matchedLocation != '/') {
        return '/login';
      }

      if (isAuthenticated && isLoggingIn) {
        final role = authService.user?.role;
        if (role == UserRole.ADMIN) return '/admin';
        if (role == UserRole.HOTEL_OWNER) return '/owner';
        return '/customer';
      }

      // Per-role route guard: admin screens are ADMIN-only, owner screens are
      // OWNER-only. Customer-flow routes stay open to any authenticated role.
      final loc = state.matchedLocation;
      final role = authService.user?.role;
      if (loc.startsWith('/admin') && role != UserRole.ADMIN) {
        return role == UserRole.HOTEL_OWNER ? '/owner' : '/customer';
      }
      if (loc.startsWith('/owner') && role != UserRole.HOTEL_OWNER) {
        return role == UserRole.ADMIN ? '/admin' : '/customer';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashController(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginController(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterController(),
      ),
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerHomeController(),
      ),
      GoRoute(
        path: '/owner',
        builder: (context, state) => const OwnerDashboardController(),
      ),
      GoRoute(
        path: '/owner/hotels',
        builder: (context, state) => const OwnerHotelsController(),
      ),
      GoRoute(
        path: '/owner/add-hotel',
        builder: (context, state) => const AddHotelController(),
      ),
      GoRoute(
        path: '/owner/add-room',
        builder: (context, state) => const AddRoomController(),
      ),
      GoRoute(
        path: '/owner/bookings',
        builder: (context, state) => const OwnerBookingsController(),
      ),
      GoRoute(
        path: '/owner/manage-facilities/:hotelId',
        builder: (context, state) => ManageFacilitiesController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-gallery/:hotelId',
        builder: (context, state) => ManageGalleryController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-food/:hotelId',
        builder: (context, state) => ManageFoodController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-services/:hotelId',
        builder: (context, state) => ManageExtraServicesController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-deals/:hotelId',
        builder: (context, state) => ManageDealsController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-coupons/:hotelId',
        builder: (context, state) => ManageCouponsController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/wallet',
        builder: (context, state) => const OwnerWalletController(),
      ),
      GoRoute(
        path: '/owner/reports',
        builder: (context, state) => const OwnerReportsController(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardController(),
      ),
      GoRoute(
        path: '/admin/pending-hotels',
        builder: (context, state) => const PendingHotelsController(),
      ),
      GoRoute(
        path: '/admin/reviews',
        builder: (context, state) => const ReviewModerationController(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const UserManagementController(),
      ),
      GoRoute(
        path: '/hotel/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return HotelDetailsController(hotelId: id);
        },
      ),
      GoRoute(
        path: '/booking-checkout',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingCheckoutController(
            hotel: extra['hotel'] as Hotel,
            room: extra['room'] as Room,
          );
        },
      ),
      GoRoute(
        path: '/payment-gateway',
        builder: (context, state) {
          final url = state.extra as String;
          return PaymentGatewayController(url: url);
        },
      ),
      GoRoute(
        path: '/wishlist',
        builder: (context, state) => const MyWishlistController(),
      ),
      GoRoute(
        path: '/invoice/:bookingId',
        builder: (context, state) => InvoiceViewerController(bookingId: int.parse(state.pathParameters['bookingId']!)),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationListController(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportCenterController(),
      ),
      GoRoute(
        path: '/support/ticket/:id',
        builder: (context, state) => TicketDetailsController(ticketId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileController(),
      ),
      GoRoute(
        path: '/location-browse',
        builder: (context, state) => const LocationBrowseController(),
      ),
      GoRoute(
        path: '/online-checkin/:bookingId',
        builder: (context, state) => OnlineCheckinController(bookingId: int.parse(state.pathParameters['bookingId']!)),
      ),
      GoRoute(
        path: '/my-checkins',
        builder: (context, state) => const MyCheckinsController(),
      ),
      GoRoute(
        path: '/my-payments',
        builder: (context, state) => const MyPaymentsController(),
      ),
      GoRoute(
        path: '/admin/manage-locations',
        builder: (context, state) => const ManageLocationsController(),
      ),
      GoRoute(
        path: '/admin/audit',
        builder: (context, state) => const AuditLogsController(),
      ),
      GoRoute(
        path: '/admin/reports',
        builder: (context, state) => const PlatformReportsController(),
      ),
      GoRoute(
        path: '/admin/broadcast',
        builder: (context, state) => const AdminBroadcastController(),
      ),
      GoRoute(
        path: '/admin/finance',
        builder: (context, state) => const AdminFinanceController(),
      ),
      GoRoute(
        path: '/admin/receipt-lookup',
        builder: (context, state) => const ReceiptLookupController(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const EmailVerifyController(),
      ),
      GoRoute(
        path: '/submit-review',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return SubmitReviewController(hotelId: extra['hotelId'], hotelName: extra['hotelName']);
        },
      ),
      GoRoute(
        path: '/owner/manage-room-availability/:hotelId',
        builder: (context, state) => ManageRoomAvailabilityController(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
    ],
  );
}

