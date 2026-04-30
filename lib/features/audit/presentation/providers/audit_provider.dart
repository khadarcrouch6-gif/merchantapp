import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/audit_log.dart';

class AuditNotifier extends StateNotifier<List<AuditLog>> {
  AuditNotifier() : super([]);

  void log({
    required String userId,
    required String userName,
    String? branchId,
    required AuditAction action,
    required String resource,
    required String details,
  }) {
    final newLog = AuditLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      userName: userName,
      branchId: branchId,
      action: action,
      resource: resource,
      details: details,
      timestamp: DateTime.now(),
    );
    state = [newLog, ...state];
  }

  List<AuditLog> getFilteredLogs(String? branchId) {
    if (branchId == null) return state;
    return state.where((log) => log.branchId == branchId).toList();
  }
}

final auditProvider = StateNotifierProvider<AuditNotifier, List<AuditLog>>((ref) {
  return AuditNotifier();
});
