import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/shared/splash_screen.dart';
import '../../screens/customer/customer_home.dart';
import '../../screens/hotel_owner/owner_dashboard.dart';
import '../../screens/admin/admin_dashboard.dart';
import '../../screens/customer/hotel_details.dart';
import '../../screens/customer/booking_checkout.dart';
import '../../screens/customer/payment_gateway.dart';
import '../../screens/hotel_owner/owner_hotels.dart';
import '../../screens/hotel_owner/add_hotel.dart';
import '../../screens/hotel_owner/add_room.dart';
import '../../screens/hotel_owner/owner_bookings.dart';
import '../../screens/admin/pending_hotels.dart';
import '../../screens/admin/review_moderation.dart';
import '../../screens/admin/user_management.dart';
import '../../screens/hotel_owner/manage_facilities.dart';
import '../../screens/hotel_owner/manage_gallery.dart';
import '../../screens/hotel_owner/manage_food.dart';
import '../../screens/hotel_owner/manage_extra_services.dart';
import '../../screens/hotel_owner/manage_deals.dart';
import '../../screens/hotel_owner/manage_coupons.dart';
import '../../screens/hotel_owner/owner_wallet.dart';
import '../../screens/hotel_owner/owner_reports.dart';
import '../../screens/customer/my_wishlist.dart';
import '../../screens/customer/invoice_viewer.dart';
import '../../screens/customer/support_center.dart';
import '../../screens/shared/notification_list.dart';
import '../../screens/shared/ticket_details.dart';
import '../../screens/shared/profile_screen.dart';
import '../../screens/customer/location_browse.dart';
import '../../screens/customer/online_checkin.dart';
import '../../screens/customer/my_checkins.dart';
import '../../screens/customer/my_payments.dart';
import '../../screens/admin/manage_locations.dart';
import '../../screens/admin/audit_logs.dart';
import '../../screens/admin/platform_reports.dart';
import '../../screens/admin/admin_finance.dart';
import '../../screens/admin/receipt_lookup.dart';
import '../../screens/admin/admin_broadcast.dart';
import '../../screens/auth/email_verify.dart';
import '../../screens/customer/submit_review.dart';
import '../../screens/hotel_owner/manage_room_availability.dart';
import '../../models/hotel_models.dart';
import '../../models/room_models.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authProvider = context.read<AuthProvider>();
      final bool isAuthenticated = authProvider.isAuthenticated;
      final bool isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isAuthenticated && !isLoggingIn && state.matchedLocation != '/') {
        return '/login';
      }

      if (isAuthenticated && isLoggingIn) {
        final role = authProvider.user?.role;
        if (role == UserRole.ADMIN) return '/admin';
        if (role == UserRole.HOTEL_OWNER) return '/owner';
        return '/customer';
      }

      // Per-role route guard: admin screens are ADMIN-only, owner screens are
      // OWNER-only. Customer-flow routes stay open to any authenticated role.
      final loc = state.matchedLocation;
      final role = authProvider.user?.role;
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
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: '/owner',
        builder: (context, state) => const OwnerDashboardScreen(),
      ),
      GoRoute(
        path: '/owner/hotels',
        builder: (context, state) => const OwnerHotelsScreen(),
      ),
      GoRoute(
        path: '/owner/add-hotel',
        builder: (context, state) => const AddHotelScreen(),
      ),
      GoRoute(
        path: '/owner/add-room',
        builder: (context, state) => const AddRoomScreen(),
      ),
      GoRoute(
        path: '/owner/bookings',
        builder: (context, state) => const OwnerBookingsScreen(),
      ),
      GoRoute(
        path: '/owner/manage-facilities/:hotelId',
        builder: (context, state) => ManageFacilitiesScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-gallery/:hotelId',
        builder: (context, state) => ManageGalleryScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-food/:hotelId',
        builder: (context, state) => ManageFoodScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-services/:hotelId',
        builder: (context, state) => ManageExtraServicesScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-deals/:hotelId',
        builder: (context, state) => ManageDealsScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/manage-coupons/:hotelId',
        builder: (context, state) => ManageCouponsScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
      GoRoute(
        path: '/owner/wallet',
        builder: (context, state) => const OwnerWalletScreen(),
      ),
      GoRoute(
        path: '/owner/reports',
        builder: (context, state) => const OwnerReportsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/pending-hotels',
        builder: (context, state) => const PendingHotelsScreen(),
      ),
      GoRoute(
        path: '/admin/reviews',
        builder: (context, state) => const ReviewModerationScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const UserManagementScreen(),
      ),
      GoRoute(
        path: '/hotel/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return HotelDetailsScreen(hotelId: id);
        },
      ),
      GoRoute(
        path: '/booking-checkout',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingCheckoutScreen(
            hotel: extra['hotel'] as Hotel,
            room: extra['room'] as Room,
          );
        },
      ),
      GoRoute(
        path: '/payment-gateway',
        builder: (context, state) {
          final url = state.extra as String;
          return PaymentGatewayScreen(url: url);
        },
      ),
      GoRoute(
        path: '/wishlist',
        builder: (context, state) => const MyWishlistScreen(),
      ),
      GoRoute(
        path: '/invoice/:bookingId',
        builder: (context, state) => InvoiceViewerScreen(bookingId: int.parse(state.pathParameters['bookingId']!)),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationListScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportCenterScreen(),
      ),
      GoRoute(
        path: '/support/ticket/:id',
        builder: (context, state) => TicketDetailsScreen(ticketId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/location-browse',
        builder: (context, state) => const LocationBrowseScreen(),
      ),
      GoRoute(
        path: '/online-checkin/:bookingId',
        builder: (context, state) => OnlineCheckinScreen(bookingId: int.parse(state.pathParameters['bookingId']!)),
      ),
      GoRoute(
        path: '/my-checkins',
        builder: (context, state) => const MyCheckInsScreen(),
      ),
      GoRoute(
        path: '/my-payments',
        builder: (context, state) => const MyPaymentsScreen(),
      ),
      GoRoute(
        path: '/admin/manage-locations',
        builder: (context, state) => const ManageLocationsScreen(),
      ),
      GoRoute(
        path: '/admin/audit',
        builder: (context, state) => const AuditLogsScreen(),
      ),
      GoRoute(
        path: '/admin/reports',
        builder: (context, state) => const AdminPlatformReportsScreen(),
      ),
      GoRoute(
        path: '/admin/broadcast',
        builder: (context, state) => const AdminBroadcastScreen(),
      ),
      GoRoute(
        path: '/admin/finance',
        builder: (context, state) => const AdminFinanceScreen(),
      ),
      GoRoute(
        path: '/admin/receipt-lookup',
        builder: (context, state) => const ReceiptLookupScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const EmailVerifyScreen(),
      ),
      GoRoute(
        path: '/submit-review',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return SubmitReviewScreen(hotelId: extra['hotelId'], hotelName: extra['hotelName']);
        },
      ),
      GoRoute(
        path: '/owner/manage-room-availability/:hotelId',
        builder: (context, state) => ManageRoomAvailabilityScreen(hotelId: int.parse(state.pathParameters['hotelId']!)),
      ),
    ],
  );
}
