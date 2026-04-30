import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/expenses_provider.dart';
import '../../domain/models/expense.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final branchId = user?.isAdmin == true ? null : user?.branchId;
    final expenses = ref.watch(expensesProvider.notifier).getFilteredExpenses(branchId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maamulka Kharashaadka'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          final expense = expenses[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.redAccent,
                child: Icon(Icons.money_off, color: Colors.white),
              ),
              title: Text(expense.title),
              subtitle: Text('${expense.category.name.toUpperCase()} - ${expense.date.toString().substring(0, 16)}'),
              trailing: Text(
                '-\$${expense.amount.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseDialog(context, ref, user?.id, user?.branchId),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, WidgetRef ref, String? userId, String? branchId) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    ExpenseCategory selectedCategory = ExpenseCategory.other;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Ku dar Kharash Cusub'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Sababta (Title)', hintText: 'tusaale: Korontada'),
                ),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Lacagta (Amount \$)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ExpenseCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Nooca Kharashka'),
                  items: ExpenseCategory.values.map((cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat.name.toUpperCase()),
                  )).toList(),
                  onChanged: (val) => setState(() => selectedCategory = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Ka noqo')),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0.0;
                if (titleController.text.isNotEmpty && amount > 0) {
                  final expense = Expense(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    amount: amount,
                    category: selectedCategory,
                    date: DateTime.now(),
                    branchId: branchId,
                    recordedBy: userId ?? 'unknown',
                  );
                  ref.read(expensesProvider.notifier).addExpense(expense);
                  Navigator.pop(context);
                }
              },
              child: const Text('Xafid'),
            ),
          ],
        ),
      ),
    );
  }
}
