import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuthService.dart';
import '../../service/SupportService.dart';
import 'package:intl/intl.dart';

class TicketDetailsController extends StatefulWidget {
  final int ticketId;
  const TicketDetailsController({super.key, required this.ticketId});

  @override
  State<TicketDetailsController> createState() => _TicketDetailsControllerState();
}

class _TicketDetailsControllerState extends State<TicketDetailsController> {
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupportService>().fetchTicketReplies(widget.ticketId);
    });
  }

  void _handleSend() async {
    if (_messageController.text.trim().isEmpty) return;
    final auth = context.read<AuthService>();
    final success = await context.read<SupportService>().sendReply(
      ticketId: widget.ticketId,
      message: _messageController.text,
      senderId: auth.user!.id,
      senderRole: auth.user!.role.name,
    );
    if (success) _messageController.clear();
  }

  void _showAssignDialog() {
    final _agentIdController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign to Agent'),
        content: TextField(
          controller: _agentIdController,
          decoration: const InputDecoration(labelText: 'Agent ID'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await context.read<SupportService>().assignTicket(widget.ticketId, int.parse(_agentIdController.text));
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ticket assigned!')));
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supportProvider = context.watch<SupportService>();
    final auth = context.watch<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Chat'),
        actions: [
          if (auth.user?.role.name == 'ADMIN')
            IconButton(icon: const Icon(Icons.person_add), onPressed: _showAssignDialog),
          if (auth.user?.role.name == 'ADMIN' || auth.user?.role.name == 'HOTEL_OWNER')
            IconButton(
              icon: const Icon(Icons.priority_high),
              onPressed: () => context.read<SupportService>().escalateTicket(widget.ticketId),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: supportProvider.replies.length,
              itemBuilder: (context, index) {
                final reply = supportProvider.replies[index];
                final isMe = reply.senderId == context.read<AuthService>().user?.id;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(reply.message, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                        Text(
                          DateFormat('hh:mm a').format(reply.createdAt),
                          style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(hintText: 'Type a message...'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send), onPressed: _handleSend),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
