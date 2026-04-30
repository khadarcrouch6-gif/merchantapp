import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/supplier_provider.dart';
import '../../domain/models/supplier.dart';

class SupplierManagementScreen extends ConsumerWidget {
  const SupplierManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(supplierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maamulka Suppliers'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: suppliers.length,
        itemBuilder: (context, index) {
          final supplier = suppliers[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.blueAccent,
                child: Icon(Icons.business, color: Colors.white),
              ),
              title: Text(supplier.name),
              subtitle: Text('Contact: ${supplier.contactPerson} - ${supplier.phone}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Deynta (Debt):', style: TextStyle(fontSize: 10)),
                  Text(
                    '\$${supplier.balance.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: supplier.balance > 0 ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              onTap: () => _showSupplierActions(context, ref, supplier),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSupplierDialog(context, ref),
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }

  void _showSupplierActions(BuildContext context, WidgetRef ref, Supplier supplier) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.payment, color: Colors.green),
            title: const Text('Bixi Deynta (Pay Debt)'),
            onTap: () {
              Navigator.pop(context);
              _showPaymentDialog(context, ref, supplier);
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit, color: Colors.orange),
            title: const Text('Edit Details'),
            onTap: () {
              Navigator.pop(context);
              _showSupplierDialog(context, ref, supplier: supplier);
            },
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref, Supplier supplier) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pay to ${supplier.name}'),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount to pay (\$)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0.0;
              if (amount > 0) {
                ref.read(supplierProvider.notifier).paySupplier(supplier.id, amount);
                Navigator.pop(context);
              }
            },
            child: const Text('Confirm Payment'),
          ),
        ],
      ),
    );
  }

  void _showSupplierDialog(BuildContext context, WidgetRef ref, {Supplier? supplier}) {
    final nameController = TextEditingController(text: supplier?.name);
    final contactController = TextEditingController(text: supplier?.contactPerson);
    final phoneController = TextEditingController(text: supplier?.phone);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(supplier == null ? 'Add Supplier' : 'Edit Supplier'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Company Name')),
            TextField(controller: contactController, decoration: const InputDecoration(labelText: 'Contact Person')),
            TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final newSupplier = Supplier(
                  id: supplier?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  contactPerson: contactController.text,
                  phone: phoneController.text,
                  balance: supplier?.balance ?? 0.0,
                );

                if (supplier == null) {
                  ref.read(supplierProvider.notifier).addSupplier(newSupplier);
                } else {
                  ref.read(supplierProvider.notifier).updateSupplier(newSupplier);
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
