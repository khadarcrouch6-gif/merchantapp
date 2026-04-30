import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/pos/presentation/providers/sales_provider.dart';
import '../../../../features/expenses/presentation/providers/expenses_provider.dart';

class MonthlyData {
  final String month;
  final double sales;
  final double profit;

  MonthlyData(this.month, this.sales, this.profit);
}

class ProductPerformance {
  final String name;
  final int quantity;
  final double revenue;

  ProductPerformance(this.name, this.quantity, this.revenue);
}

final advancedReportsProvider = Provider((ref) {
  final sales = ref.watch(salesProvider);
  final expenses = ref.watch(expensesProvider);

  // 1. Calculate Net Profit
  double totalRevenue = sales.fold(0, (sum, s) => sum + s.totalAmount);
  double totalCostOfGoods = sales.fold(0, (sum, s) {
    return sum + s.items.fold(0, (itemSum, item) => itemSum + (item.costPrice * item.quantity));
  });
  double totalExpenses = expenses.fold(0, (sum, e) => sum + e.amount);
  double netProfit = totalRevenue - totalCostOfGoods - totalExpenses;

  // 2. Top Products
  Map<String, ProductPerformance> productMap = {};
  for (var sale in sales) {
    for (var item in sale.items) {
      if (productMap.containsKey(item.productName)) {
        final existing = productMap[item.productName]!;
        productMap[item.productName] = ProductPerformance(
          item.productName,
          existing.quantity + item.quantity,
          existing.revenue + item.total,
        );
      } else {
        productMap[item.productName] = ProductPerformance(item.productName, item.quantity, item.total);
      }
    }
  }
  final topProducts = productMap.values.toList()..sort((a, b) => b.quantity.compareTo(a.quantity));

  // 3. Monthly Sales (Simplified for now)
  // In a real app, we would group by Month-Year
  
  return {
    'netProfit': netProfit,
    'totalRevenue': totalRevenue,
    'totalExpenses': totalExpenses,
    'totalCostOfGoods': totalCostOfGoods,
    'topProducts': topProducts.take(5).toList(),
  };
});
