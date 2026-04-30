import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../domain/models/shift.dart';

class CurrentShiftNotifier extends StateNotifier<Shift?> {
  CurrentShiftNotifier() : super(null);

  void openShift(String userId, String userName, String? branchId, double startingCash) {
    state = Shift(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      userName: userName,
      branchId: branchId,
      startTime: DateTime.now(),
      startingCash: startingCash,
      status: ShiftStatus.open,
    );
  }

  void recordSale(double amount, bool isCash) {
    if (state == null) return;
    if (isCash) {
      state = state!.copyWith(totalSalesCash: state!.totalSalesCash + amount);
    } else {
      state = state!.copyWith(totalSalesMobile: state!.totalSalesMobile + amount);
    }
  }

  void reset() {
    state = null;
  }
}

final shiftProvider = StateNotifierProvider<CurrentShiftNotifier, Shift?>((ref) {
  return CurrentShiftNotifier();
});

class AllShiftsNotifier extends StateNotifier<List<Shift>> {
  final Box<Shift> _box;

  AllShiftsNotifier(this._box) : super([]) {
    _loadShifts();
  }

  void _loadShifts() {
    if (_box.isEmpty) {
      _box.addAll(_initialShifts);
    }
    state = _box.values.toList().reversed.toList();
  }

  static final List<Shift> _initialShifts = [
    Shift(
      id: '1',
      userId: 'u1',
      userName: 'Ahmed Sales',
      branchId: 'b1',
      startTime: DateTime.now().subtract(const Duration(hours: 8)),
      endTime: DateTime.now().subtract(const Duration(hours: 1)),
      startingCash: 50.0,
      totalSalesCash: 200.0,
      totalSalesMobile: 150.0,
      closingCash: 250.0,
      status: ShiftStatus.approved,
    ),
  ];

  void addShift(Shift shift) {
    _box.put(shift.id, shift);
    state = _box.values.toList().reversed.toList();
  }

  void approveShift(String id, String managerName, String? notes) {
    final shift = _box.get(id);
    if (shift != null) {
      final updated = shift.copyWith(
        status: ShiftStatus.approved,
        approvedBy: managerName,
        notes: notes,
      );
      _box.put(id, updated);
      state = _box.values.toList().reversed.toList();
    }
  }

  void rejectShift(String id, String managerName, String? notes) {
    final shift = _box.get(id);
    if (shift != null) {
      final updated = shift.copyWith(
        status: ShiftStatus.rejected,
        approvedBy: managerName,
        notes: notes,
      );
      _box.put(id, updated);
      state = _box.values.toList().reversed.toList();
    }
  }

  List<Shift> getPendingShifts(String? branchId) {
    return state.where((s) => 
      s.status == ShiftStatus.closed && 
      (branchId == null || s.branchId == branchId)
    ).toList();
  }
}

final allShiftsProvider = StateNotifierProvider<AllShiftsNotifier, List<Shift>>((ref) {
  final box = Hive.box<Shift>('shifts');
  return AllShiftsNotifier(box);
});
