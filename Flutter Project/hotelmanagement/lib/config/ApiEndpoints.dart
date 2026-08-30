import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8085';
    }
    return 'http://10.0.2.2:8085';
  }

  static const String apiPrefix = '/api';

  // Auth
  static const String login = '$apiPrefix/auth/login';
  static const String register = '$apiPrefix/auth/register';
  static const String verifyEmail = '$apiPrefix/auth/verify';
  static const String forgotPassword = '$apiPrefix/auth/forgot-password';
  static const String resetPassword = '$apiPrefix/auth/reset-password';
  static const String changePassword = '$apiPrefix/auth/change-password';

  // Hotels
  static const String hotels = '$apiPrefix/hotels';
  static const String approvedHotels = '$apiPrefix/hotels/approved';
  static const String allHotels = '$apiPrefix/hotels/all';
  static const String pendingHotels = '$apiPrefix/hotels/pending';
  static String ownerHotels(int ownerId) => '$apiPrefix/hotels/owner/$ownerId';
  static String hotelById(int id) => '$apiPrefix/hotels/$id';
  static String approveHotel(int id) => '$apiPrefix/hotels/$id/approve';
  static String rejectHotel(int id) => '$apiPrefix/hotels/$id/reject';

  // Rooms
  static const String rooms = '$apiPrefix/rooms';
  static String hotelRooms(int hotelId) => '$apiPrefix/rooms/hotel/$hotelId';
  static String availableRooms(int hotelId) => '$apiPrefix/rooms/hotel/$hotelId/available';
  static String roomById(int id) => '$apiPrefix/rooms/$id';

  // Bookings
  static const String bookings = '$apiPrefix/bookings';
  static String customerBookings(int customerId) => '$apiPrefix/bookings/customer/$customerId';
  static String ownerBookings(int ownerId) => '$apiPrefix/bookings/owner/$ownerId';
  static String hotelBookings(int hotelId) => '$apiPrefix/bookings/hotel/$hotelId';
  static String bookingById(int id) => '$apiPrefix/bookings/$id';
  static String onlineCheckin(int id) => '$apiPrefix/bookings/$id/online-checkin';

  // Payments
  static const String payments = '$apiPrefix/payments';
  static String sslInit(int bookingId) => '$apiPrefix/payments/sslcommerz/init/$bookingId';

  // Dashboard
  static String ownerDashboardStats(int ownerId) => '$apiPrefix/hotel-owner-dashboard/stats/$ownerId';

  // Image Paths
  static String getImageUrl(String path) {
    if (path.startsWith('http')) return path;
    return '$baseUrl$path';
  }
}
