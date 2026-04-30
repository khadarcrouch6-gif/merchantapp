import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/expense.dart';

class ExpensesNotifier extends StateNotifier<List<Expense>> {
  ExpensesNotifier() : super([]);

  void addExpense(Expense expense) {
    state = [expense, ...state];
  }

  void deleteExpense(String id) {
    state = state.where((e) => e.id != id).toList();
  }

  double getTodayTotalExpenses(String? branchId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return state
        .where((e) => e.date.isAfter(today) && (branchId == null || e.branchId == branchId))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  List<Expense> getFilteredExpenses(String? branchId) {
    if (branchId == null) return state;
    return state.where((e) => e.branchId == branchId).toList();
  }
}

final expensesProvider = StateNotifierProvider<ExpensesNotifier, List<Expense>>((ref) {
  return ExpensesNotifier();
});
