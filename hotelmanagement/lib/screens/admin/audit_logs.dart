import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/audit_provider.dart';
import 'package:intl/intl.dart';

class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuditProvider>().fetchAuditLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auditProvider = context.watch<AuditProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('System Audit Logs')),
      body: auditProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: auditProvider.logs.length,
              itemBuilder: (context, index) {
                final log = auditProvider.logs[index];
                return ListTile(
                  title: Text('${log.action} - ${log.entityType}'),
                  subtitle: Text('By: ${log.performedBy} on ${DateFormat('MMM dd, hh:mm a').format(log.timestamp)}'),
                  trailing: Text('#${log.entityId}'),
                );
              },
            ),
    );
  }
}
