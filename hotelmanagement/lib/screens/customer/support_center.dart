import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/support_provider.dart';
import 'package:go_router/go_router.dart';

class SupportCenterScreen extends StatefulWidget {
  const SupportCenterScreen({super.key});

  @override
  State<SupportCenterScreen> createState() => _SupportCenterScreenState();
}

class _SupportCenterScreenState extends State<SupportCenterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<SupportProvider>().fetchCustomerTickets(userId);
      }
    });
  }

  void _showCreateTicketDialog() {
    final _subjectController = TextEditingController();
    final _messageController = TextEditingController();
    String _priority = 'LOW';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Support Ticket'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _subjectController, decoration: const InputDecoration(labelText: 'Subject')),
              TextField(controller: _messageController, decoration: const InputDecoration(labelText: 'Message'), maxLines: 3),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                items: ['LOW', 'MEDIUM', 'HIGH', 'URGENT'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (v) => _priority = v!,
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              await context.read<SupportProvider>().createTicket(
                subject: _subjectController.text,
                message: _messageController.text,
                priority: _priority,
                customerId: auth.user!.id,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supportProvider = context.watch<SupportProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Support Center')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTicketDialog,
        child: const Icon(Icons.add_comment),
      ),
      body: supportProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : supportProvider.tickets.isEmpty
              ? const Center(child: Text('No support tickets found.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: supportProvider.tickets.length,
                  itemBuilder: (context, index) {
                    final ticket = supportProvider.tickets[index];
                    return Card(
                      child: ListTile(
                        title: Text(ticket.subject),
                        subtitle: Text('Status: ${ticket.status.name} • Priority: ${ticket.priority.name}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => context.push('/support/ticket/${ticket.id}'),
                      ),
                    );
                  },
                ),
    );
  }
}
