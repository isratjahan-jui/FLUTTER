import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:eventsource/eventsource.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../config/DioConfig.dart';
import '../config/ApiEndpoints.dart';
import '../model/AppNotification.dart';

class NotificationService with ChangeNotifier {
  final DioConfig _dioClient = DioConfig();
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  EventSource? _eventSource;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  NotificationService() {
    _initLocalNotifications();
  }

  Future<void> _initLocalNotifications() async {
    if (kIsWeb) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _localNotifications.initialize(initSettings);
  }

  Future<void> fetchNotifications(int userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/notifications/user/$userId');
      _notifications = (response.data as List).map((e) => AppNotification.fromJson(e)).toList();
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  void subscribeToNotifications(int userId) async {
    if (_eventSource != null) return;

    final url = '${ApiEndpoints.baseUrl}${ApiEndpoints.apiPrefix}/notifications/subscribe/$userId';
    try {
      _eventSource = await EventSource.connect(url);
      _eventSource!.listen((Event event) {
        if (event.data != null) {
          final data = jsonDecode(event.data!);
          final notification = AppNotification.fromJson(data);
          
          _notifications.insert(0, notification);
          if (!notification.isRead) _unreadCount++;
          
          _showLocalNotification(notification);
          notifyListeners();
        }
      });
    } catch (e) {
      debugPrint('SSE Connection Error: $e');
    }
  }

  void unsubscribe() {
    // EventSource doesn't have a direct close, but we can stop listening or let it GC
    // Some implementations use a subscription and cancel it.
    _eventSource = null;
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      await _dioClient.put('${ApiEndpoints.apiPrefix}/notifications/$notificationId/read');
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1 && !_notifications[index].isRead) {
        _notifications[index] = AppNotification(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          type: _notifications[index].type,
          isRead: true,
          createdAt: _notifications[index].createdAt,
          data: _notifications[index].data,
        );
        _unreadCount--;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> _showLocalNotification(AppNotification notification) async {
    if (kIsWeb) {
      // For web, you might want to use the browser's Notification API
      // But for now, we'll just skip local push to avoid errors
      return;
    }
    const androidDetails = AndroidNotificationDetails(
      'hotel_notifications',
      'Hotel Management',
      importance: Importance.max,
      priority: Priority.high,
    );
    const platformDetails = NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      notification.id,
      notification.title,
      notification.message,
      platformDetails,
    );
  }

  Future<bool> broadcastNotification(String title, String message, {String role = 'CUSTOMER'}) async {
    try {
      // Backend: @PostMapping("/broadcast") + @RequestParam Role role
      await _dioClient.post(
        '${ApiEndpoints.apiPrefix}/notifications/broadcast?role=$role',
        data: {'title': title, 'message': message},
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> promotionalNotification(String title, String message) async {
    try {
      await _dioClient.post('${ApiEndpoints.apiPrefix}/notifications/promotional', data: {'title': title, 'message': message});
      return true;
    } catch (e) {
      return false;
    }
  }
}
