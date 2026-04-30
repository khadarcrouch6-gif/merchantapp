import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:merchantapp/features/pos/presentation/providers/shift_provider.dart';
import 'package:merchantapp/features/pos/domain/models/shift.dart';
import 'package:merchantapp/features/auth/presentation/providers/auth_provider.dart';

class ShiftManagementScreen extends ConsumerWidget {
  const ShiftManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final branchId = user?.isAdmin == true ? null : user?.branchId;
    final shifts = ref.watch(allShiftsProvider).where((s) => 
      branchId == null || s.branchId == branchId
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maamulka Shift-yada'),
      ),
      body: shifts.isEmpty
          ? const Center(child: Text('Ma jiraan shift-iyo la xiray weli.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: shifts.length,
              itemBuilder: (context, index) {
                final shift = shifts[index];
                return _ShiftCard(shift: shift);
              },
            ),
    );
  }
}

class _ShiftCard extends ConsumerWidget {
  final Shift shift;
  const _ShiftCard({required this.shift});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPending = shift.status == ShiftStatus.closed;
    final color = _getStatusColor(shift.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(Icons.access_time, color: color),
        ),
        title: Text('${shift.userName} - ${shift.status.name.toUpperCase()}'),
        subtitle: Text('Xiray: ${shift.endTime?.toString().substring(0, 16) ?? 'N/A'}'),
        trailing: isPending
            ? const Icon(Icons.pending, color: Colors.orange)
            : Icon(Icons.check_circle, color: color),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row('Bilowga (Starting):', '\$${shift.startingCash.toStringAsFixed(2)}'),
                _row('Iibka Cash-ka:', '\$${shift.totalSalesCash.toStringAsFixed(2)}'),
                _row('Iibka Mobile-ka:', '\$${shift.totalSalesMobile.toStringAsFixed(2)}'),
                const Divider(),
                _row('Lacagta Laga Rabo:', '\$${shift.expectedCash.toStringAsFixed(2)}', isBold: true),
                _row('Lacagta Gacanta:', '\$${(shift.closingCash ?? 0.0).toStringAsFixed(2)}', isBold: true),
                _row('Farqiga (Diff):', '\$${shift.difference.toStringAsFixed(2)}', 
                  color: shift.difference == 0 ? Colors.green : Colors.red),
                if (shift.approvedBy != null) ...[
                  const SizedBox(height: 8),
                  Text('Approved by: ${shift.approvedBy}', style: const TextStyle(fontStyle: FontStyle.italic)),
                ],
                if (isPending) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _handleApproval(context, ref, shift, false),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('REJECT'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _handleApproval(context, ref, shift, true),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                          child: const Text('APPROVE'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: color,
          )),
        ],
      ),
    );
  }

  void _handleApproval(BuildContext context, WidgetRef ref, Shift shift, bool approve) {
    final manager = ref.read(authProvider);
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(approve ? 'Approve Shift' : 'Reject Shift'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(labelText: 'Notes (Optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (approve) {
                ref.read(allShiftsProvider.notifier).approveShift(shift.id, manager?.name ?? 'Admin', notesController.text);
              } else {
                ref.read(allShiftsProvider.notifier).rejectShift(shift.id, manager?.name ?? 'Admin', notesController.text);
              }
              Navigator.pop(context);
            },
            child: Text(approve ? 'Confirm Approve' : 'Confirm Reject'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ShiftStatus status) {
    switch (status) {
      case ShiftStatus.open: return Colors.blue;
      case ShiftStatus.closed: return Colors.orange;
      case ShiftStatus.approved: return Colors.green;
      case ShiftStatus.rejected: return Colors.red;
    }
  }
}
