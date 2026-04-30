import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:merchantapp/features/pos/presentation/providers/shift_provider.dart';
import 'package:merchantapp/features/auth/presentation/providers/auth_provider.dart';
import 'package:merchantapp/features/pos/domain/models/shift.dart';

class OpenShiftDialog extends ConsumerStatefulWidget {
  const OpenShiftDialog({super.key});

  @override
  ConsumerState<OpenShiftDialog> createState() => _OpenShiftDialogState();
}

class _OpenShiftDialogState extends ConsumerState<OpenShiftDialog> {
  final TextEditingController _cashController = TextEditingController(text: '0.00');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Open New Shift'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Enter starting cash in drawer:'),
          const SizedBox(height: 16),
          TextField(
            controller: _cashController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Starting Cash (\$)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final user = ref.read(authProvider);
            final cash = double.tryParse(_cashController.text) ?? 0.0;
            if (user != null) {
              ref.read(shiftProvider.notifier).openShift(
                user.id, 
                user.name, 
                user.branchId, 
                cash,
              );
              Navigator.pop(context);
            }
          },
          child: const Text('OPEN SHIFT'),
        ),
      ],
    );
  }
}

class CloseShiftDialog extends ConsumerStatefulWidget {
  const CloseShiftDialog({super.key});

  @override
  ConsumerState<CloseShiftDialog> createState() => _CloseShiftDialogState();
}

class _CloseShiftDialogState extends ConsumerState<CloseShiftDialog> {
  final TextEditingController _actualCashController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final shift = ref.watch(shiftProvider);
    if (shift == null) return const SizedBox.shrink();

    return AlertDialog(
      title: const Text('Close Current Shift'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('Started at:', shift.startTime.toString().substring(0, 16)),
          _infoRow('Starting Cash:', '\$${shift.startingCash.toStringAsFixed(2)}'),
          _infoRow('Cash Sales:', '\$${shift.totalSalesCash.toStringAsFixed(2)}'),
          _infoRow('Mobile Sales:', '\$${shift.totalSalesMobile.toStringAsFixed(2)}'),
          const Divider(),
          _infoRow('Expected Cash:', '\$${shift.expectedCash.toStringAsFixed(2)}', isBold: true),
          const SizedBox(height: 16),
          TextField(
            controller: _actualCashController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Actual Cash in Drawer (\$)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          onPressed: () {
            final actual = double.tryParse(_actualCashController.text) ?? 0.0;
            final currentShift = ref.read(shiftProvider);
            if (currentShift != null) {
              final closedShift = currentShift.copyWith(
                endTime: DateTime.now(),
                closingCash: actual,
                status: ShiftStatus.closed,
              );
              // Add to global list for managers to approve
              ref.read(allShiftsProvider.notifier).addShift(closedShift);
              ref.read(shiftProvider.notifier).reset();
            }
            Navigator.pop(context);
          },
          child: const Text('CLOSE SHIFT & LOGOUT'),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
