class ReportData {
  final double totalSales;
  final double totalProfit;
  final double totalExpenses;
  final List<TopProduct> topProducts;
  final List<DailySales> salesHistory;

  const ReportData({
    required this.totalSales,
    required this.totalProfit,
    required this.totalExpenses,
    required this.topProducts,
    required this.salesHistory,
  });
}

class TopProduct {
  final String name;
  final int salesCount;
  final double revenue;

  const TopProduct({
    required this.name,
    required this.salesCount,
    required this.revenue,
  });
}

class DailySales {
  final String date;
  final double amount;

  const DailySales({
    required this.date,
    required this.amount,
  });
}
