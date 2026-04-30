import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../domain/models/sale.dart';

class SalesNotifier extends StateNotifier<List<Sale>> {
  final Box<Sale> _box;

  SalesNotifier(this._box) : super([]) {
    _loadSales();
  }

  void _loadSales() {
    state = _box.values.toList().reversed.toList();
  }

  void addSale(Sale sale) {
    _box.put(sale.id, sale);
    state = [sale, ...state];
  }

  double getTodayTotalSales(String? branchId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return state
        .where((s) => s.timestamp.isAfter(today) && (branchId == null || s.branchId == branchId))
        .fold(0.0, (sum, s) => sum + s.totalAmount);
  }

  Map<String, double> getSalesByMethod(String? branchId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todaySales = state.where((s) => s.timestamp.isAfter(today) && (branchId == null || s.branchId == branchId));
    
    Map<String, double> totals = {};
    for (var sale in todaySales) {
      final method = sale.paymentMethod.name;
      totals[method] = (totals[method] ?? 0.0) + sale.totalAmount;
    }
    return totals;
  }

  List<Sale> getFilteredSales(String? branchId) {
    if (branchId == null) return state;
    return state.where((s) => s.branchId == branchId).toList();
  }
}

final salesProvider = StateNotifierProvider<SalesNotifier, List<Sale>>((ref) {
  final box = Hive.box<Sale>('sales');
  return SalesNotifier(box);
});
