import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audit_provider.dart';
import '../../domain/models/audit_log.dart';
import 'package:intl/intl.dart';

class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(auditProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diiwaanka Wax-ka-beddelka (Audit Logs)'),
      ),
      body: logs.isEmpty
          ? const Center(child: Text('Weli wax diiwaan ah ma jiraan.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final log = logs[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getActionColor(log.action),
                    child: Icon(_getActionIcon(log.action), color: Colors.white, size: 20),
                  ),
                  title: Text(
                    '${log.userName}: ${log.resource}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(log.details),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm:ss').format(log.timestamp),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                );
              },
            ),
    );
  }

  Color _getActionColor(AuditAction action) {
    switch (action) {
      case AuditAction.create: return Colors.green;
      case AuditAction.update: return Colors.blue;
      case AuditAction.delete: return Colors.red;
      case AuditAction.priceChange: return Colors.orange;
      case AuditAction.stockIn: return Colors.teal;
      case AuditAction.login: return Colors.indigo;
      case AuditAction.logout: return Colors.blueGrey;
    }
  }

  IconData _getActionIcon(AuditAction action) {
    switch (action) {
      case AuditAction.create: return Icons.add;
      case AuditAction.update: return Icons.edit;
      case AuditAction.delete: return Icons.delete;
      case AuditAction.priceChange: return Icons.sell;
      case AuditAction.stockIn: return Icons.inventory;
      case AuditAction.login: return Icons.login;
      case AuditAction.logout: return Icons.logout;
    }
  }
}
