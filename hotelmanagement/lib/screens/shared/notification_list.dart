import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<NotificationProvider>().fetchNotifications(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notificationProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notificationProvider.notifications.isEmpty
              ? const Center(child: Text('No notifications yet.'))
              : ListView.builder(
                  itemCount: notificationProvider.notifications.length,
                  itemBuilder: (context, index) {
                    final n = notificationProvider.notifications[index];
                    return ListTile(
                      leading: _getIcon(n.type),
                      title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.message),
                          Text(DateFormat('MMM dd, hh:mm a').format(n.createdAt), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                      tileColor: n.isRead ? null : Colors.blue.withOpacity(0.05),
                      onTap: () {
                        notificationProvider.markAsRead(n.id);
                        _handleNavigation(context, n);
                      },
                    );
                  },
                ),
    );
  }

  Widget _getIcon(dynamic type) {
    IconData iconData = Icons.notifications;
    Color color = Colors.blue;
    
    switch (type.toString().split('.').last) {
      case 'BOOKING_CONFIRMED': iconData = Icons.check_circle; color = Colors.green; break;
      case 'PAYMENT_SUCCESSFUL': iconData = Icons.payment; color = Colors.green; break;
      case 'HOTEL_APPROVED': iconData = Icons.hotel; color = Colors.blue; break;
      case 'SUPPORT_REPLIED': iconData = Icons.support_agent; color = Colors.orange; break;
    }
    return Icon(iconData, color: color);
  }

  void _handleNavigation(BuildContext context, dynamic n) {
    // Logic to navigate based on notification data
    // context.push('/relevant-route');
  }
}
