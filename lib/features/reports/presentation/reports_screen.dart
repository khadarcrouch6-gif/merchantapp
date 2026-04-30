import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pos/presentation/providers/sales_provider.dart';
import '../../pos/domain/models/sale.dart';
import '../../auth/presentation/providers/auth_provider.dart';

import 'package:go_router/go_router.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final branchId = user?.isAdmin == true ? null : user?.branchId;
    
    final sales = ref.watch(salesProvider.notifier).getFilteredSales(branchId);
    final todayTotal = ref.watch(salesProvider.notifier).getTodayTotalSales(branchId);
    final methodTotals = ref.watch(salesProvider.notifier).getSalesByMethod(branchId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: Text(user?.isAdmin == true ? 'Global Business Reports' : 'Branch Reports (${user?.branchId})'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCards(todayTotal, methodTotals),
            const SizedBox(height: 24),
            Text(
              user?.isAdmin == true ? 'All Recent Transactions' : 'Recent Branch Transactions',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildSalesList(sales),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(double total, Map<String, double> methods) {
    return Column(
      children: [
        Card(
          color: Colors.green[700],
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('TOTAL SALES TODAY', style: TextStyle(color: Colors.white, fontSize: 14)),
                Text('\$${total.toStringAsFixed(2)}', 
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _smallCard('Cash', '\$${(methods['cash'] ?? 0.0).toStringAsFixed(2)}', Colors.blue),
            _smallCard('EVC/Mobile', '\$${((methods['evc'] ?? 0.0) + (methods['sahal'] ?? 0.0) + (methods['zaad'] ?? 0.0)).toStringAsFixed(2)}', Colors.orange),
            _smallCard('Debt (Deyn)', '\$${(methods['debt'] ?? 0.0).toStringAsFixed(2)}', Colors.red),
          ],
        ),
      ],
    );
  }

  Widget _smallCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSalesList(List<Sale> sales) {
    if (sales.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(40.0),
        child: Text('Maanta weli wax iib ah ma dhacin.'),
      ));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sales.length,
      itemBuilder: (context, index) {
        final sale = sales[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getMethodColor(sale.paymentMethod),
              child: Icon(_getMethodIcon(sale.paymentMethod), color: Colors.white, size: 20),
            ),
            title: Text('Sale #${sale.id.substring(sale.id.length - 5)}'),
            subtitle: Text('${sale.timestamp.toString().substring(11, 16)} - ${sale.items.length} items'),
            trailing: Text('\$${sale.totalAmount.toStringAsFixed(2)}', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Color _getMethodColor(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash: return Colors.blue;
      case PaymentMethod.debt: return Colors.red;
      default: return Colors.orange;
    }
  }

  IconData _getMethodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash: return Icons.money;
      case PaymentMethod.debt: return Icons.warning;
      default: return Icons.phone_android;
    }
  }
}
