import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:merchantapp/features/pos/presentation/providers/pos_provider.dart';
import 'package:merchantapp/features/pos/domain/models/product.dart';
import 'package:merchantapp/features/auth/presentation/providers/auth_provider.dart';
import 'package:merchantapp/features/suppliers/presentation/providers/supplier_provider.dart';
import 'package:merchantapp/features/suppliers/domain/models/supplier.dart';
import 'package:merchantapp/features/audit/presentation/providers/audit_provider.dart';
import 'package:merchantapp/features/audit/domain/models/audit_log.dart';

import 'package:go_router/go_router.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final user = ref.watch(authProvider);
    final canManage = user?.isAdmin == true || user?.isManager == true;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Inventory Management'),
        actions: [
          if (canManage)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showProductDialog(context, ref),
            ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: product.isLowStock ? Colors.orange : Colors.blue,
                child: Text(
                  product.stock.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              title: Text(product.name),
              subtitle: Text('${product.category} - \$${product.price.toStringAsFixed(2)}'),
              trailing: canManage
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showProductDialog(context, ref, product: product),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_box, color: Colors.green),
                          onPressed: () => _showStockInDialog(context, ref, product),
                        ),
                      ],
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  void _showProductDialog(BuildContext context, WidgetRef ref, {Product? product}) {
    final nameController = TextEditingController(text: product?.name);
    final priceController = TextEditingController(text: product?.price.toString());
    final costController = TextEditingController(text: product?.costPrice.toString());
    final categoryController = TextEditingController(text: product?.category);
    final stockController = TextEditingController(text: product?.stock.toString());
    final barcodeController = TextEditingController(text: product?.barcode);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product == null ? 'Add New Product' : 'Edit Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Product Name')),
              TextField(controller: categoryController, decoration: const InputDecoration(labelText: 'Category')),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: costController,
                      decoration: const InputDecoration(labelText: 'Cost Price (\$)'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: priceController,
                      decoration: const InputDecoration(labelText: 'Sale Price (\$)'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              if (product == null)
                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Initial Stock'),
                  keyboardType: TextInputType.number,
                ),
              TextField(controller: barcodeController, decoration: const InputDecoration(labelText: 'Barcode')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newProduct = Product(
                id: product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameController.text,
                category: categoryController.text,
                price: double.tryParse(priceController.text) ?? 0.0,
                costPrice: double.tryParse(costController.text) ?? 0.0,
                stock: int.tryParse(stockController.text) ?? (product?.stock ?? 0),
                barcode: barcodeController.text,
              );

              if (product == null) {
                ref.read(productsProvider.notifier).addProduct(newProduct);
              } else {
                ref.read(productsProvider.notifier).updateProduct(newProduct);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showStockInDialog(BuildContext context, WidgetRef ref, Product product) {
    final quantityController = TextEditingController();
    final suppliers = ref.read(supplierProvider);
    Supplier? selectedSupplier;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Stock In: ${product.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity to add',
                  hintText: 'e.g. 10',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              const Text('Select Supplier (Optional):', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<Supplier>(
                value: selectedSupplier,
                isExpanded: true,
                items: suppliers.map((s) => DropdownMenuItem(
                  value: s,
                  child: Text('${s.name} (Debt: \$${s.balance.toStringAsFixed(2)})'),
                )).toList(),
                onChanged: (val) => setState(() => selectedSupplier = val),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10),
                ),
                hint: const Text('Choose a supplier'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final qty = int.tryParse(quantityController.text) ?? 0;
                if (qty > 0) {
                  ref.read(productsProvider.notifier).updateProduct(
                    product.copyWith(stock: product.stock + qty),
                  );

                  final totalCost = qty * product.costPrice;
                  final user = ref.read(authProvider);

                  if (selectedSupplier != null) {
                    ref.read(supplierProvider.notifier).addPurchaseToBalance(selectedSupplier!.id, totalCost);
                  }

                  ref.read(auditProvider.notifier).log(
                    userId: user?.id ?? 'unknown',
                    userName: user?.name ?? 'Unknown',
                    branchId: user?.branchId,
                    action: AuditAction.stockIn,
                    resource: product.name,
                    details: 'Stock-In: +$qty units. Total Cost: \$$totalCost. ${selectedSupplier != null ? "Supplier: ${selectedSupplier!.name}" : "No supplier"}',
                  );

                  Navigator.pop(context);
                }
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }
}
