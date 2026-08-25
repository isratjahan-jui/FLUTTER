import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../service/AuditService.dart';
import 'package:intl/intl.dart';

class AuditLogsController extends StatefulWidget {
  const AuditLogsController({super.key});

  @override
  State<AuditLogsController> createState() => _AuditLogsControllerState();
}

class _AuditLogsControllerState extends State<AuditLogsController> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuditService>().fetchAuditLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auditService = context.watch<AuditService>();

    return Scaffold(
      appBar: AppBar(title: const Text('System Audit Logs')),
      body: auditService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: auditService.logs.length,
              itemBuilder: (context, index) {
                final log = auditService.logs[index];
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
