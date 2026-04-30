import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/branch.dart';

class BranchNotifier extends StateNotifier<List<Branch>> {
  BranchNotifier() : super(_initialBranches);

  static final List<Branch> _initialBranches = [
    const Branch(id: 'B1', name: 'Mogadishu Main', location: 'Waberi, Mogadishu', phone: '615111111'),
    const Branch(id: 'B2', name: 'Hargeisa Branch', location: 'Hargeisa Center', phone: '634222222'),
    const Branch(id: 'B3', name: 'Garowe Branch', location: 'Garowe North', phone: '907333333'),
  ];

  void addBranch(Branch branch) {
    state = [...state, branch];
  }

  void updateBranch(Branch branch) {
    state = [
      for (final b in state)
        if (b.id == branch.id) branch else b
    ];
  }

  void toggleBranchStatus(String id) {
    state = [
      for (final b in state)
        if (b.id == id) b.copyWith(isActive: !b.isActive) else b
    ];
  }

  void deleteBranch(String id) {
    state = state.where((b) => b.id != id).toList();
  }
}

final branchProvider = StateNotifierProvider<BranchNotifier, List<Branch>>((ref) {
  return BranchNotifier();
});
