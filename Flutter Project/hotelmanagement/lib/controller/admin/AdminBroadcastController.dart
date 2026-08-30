import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/NotificationService.dart';

class AdminBroadcastController extends StatefulWidget {
  const AdminBroadcastController({super.key});

  @override
  State<AdminBroadcastController> createState() => _AdminBroadcastControllerState();
}

class _AdminBroadcastControllerState extends State<AdminBroadcastController> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isPromotional = false;
  String _targetRole = 'CUSTOMER';

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Send Notifications')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Send a real-time message to all platform users via SSE.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(labelText: 'Message'),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Promotional Notification'),
              subtitle: const Text('Check this if it is a marketing message'),
              value: _isPromotional,
              onChanged: (v) => setState(() => _isPromotional = v),
            ),
            if (!_isPromotional)
              DropdownButtonFormField<String>(
                initialValue: _targetRole,
                items: ['CUSTOMER', 'HOTEL_OWNER', 'ADMIN']
                    .map((r) => DropdownMenuItem(value: r, child: Text('Broadcast to $r')))
                    .toList(),
                onChanged: (v) => setState(() => _targetRole = v!),
                decoration: const InputDecoration(labelText: 'Target role'),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final title = _titleController.text;
                  final msg = _messageController.text;
                  if (title.isEmpty || msg.isEmpty) return;

                  final messenger = ScaffoldMessenger.of(context);
                  final success = _isPromotional
                      ? await np.promotionalNotification(title, msg)
                      : await np.broadcastNotification(title, msg, role: _targetRole);

                  if (!mounted) return;

                  if (success) {
                    _titleController.clear();
                    _messageController.clear();
                    messenger.showSnackBar(const SnackBar(content: Text('Notification sent successfully!')));
                  }
                },
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('Send Broadcast'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
