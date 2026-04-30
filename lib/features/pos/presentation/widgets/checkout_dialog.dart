import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:merchantapp/features/pos/presentation/providers/pos_provider.dart';
import 'package:merchantapp/features/pos/presentation/providers/shift_provider.dart';
import 'package:merchantapp/features/pos/presentation/providers/sales_provider.dart';
import 'package:merchantapp/features/pos/domain/models/sale.dart';
import 'package:merchantapp/features/auth/presentation/providers/auth_provider.dart';
import 'package:merchantapp/features/customers/presentation/providers/customer_provider.dart';
import 'package:merchantapp/features/customers/domain/models/customer.dart';
import 'package:merchantapp/core/services/receipt_service.dart';
import 'package:merchantapp/core/settings/presentation/providers/settings_provider.dart';
// import 'package:merchantapp/core/services/firebase_service.dart'; // Disabled for now

class CheckoutDialog extends ConsumerStatefulWidget {
  final double total;
  const CheckoutDialog({super.key, required this.total});

  @override
  ConsumerState<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends ConsumerState<CheckoutDialog> {
  String selectedPaymentMethod = 'Cash';
  Customer? selectedCustomer;
  final List<String> paymentMethods = [
    'Cash',
    'EVC Plus (Hormuud)',
    'Sahal (Golis)',
    'Zaad (Telesom)',
    'Bank Transfer',
    'Pay Later (Deyn)'
  ];

  final TextEditingController phoneController = TextEditingController();

  PaymentMethod _getPaymentMethodEnum(String method) {
    if (method == 'Cash') return PaymentMethod.cash;
    if (method.contains('EVC')) return PaymentMethod.evc;
    if (method.contains('Sahal')) return PaymentMethod.sahal;
    if (method.contains('Zaad')) return PaymentMethod.zaad;
    if (method.contains('Bank')) return PaymentMethod.bank;
    return PaymentMethod.debt;
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customerProvider);

    return AlertDialog(
      title: const Text('Complete Sale'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Amount: \$${widget.total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 20),
            const Text('Select Customer (Optional):'),
            DropdownButtonFormField<Customer>(
              // initialValue instead of value (deprecated)
              value: selectedCustomer,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 10),
              ),
              items: customers.map((c) => DropdownMenuItem(
                value: c,
                child: Text('${c.name} (${c.phone})'),
              )).toList(),
              onChanged: (val) => setState(() => selectedCustomer = val),
              hint: const Text('Select a customer'),
            ),
            const SizedBox(height: 20),
            const Text('Select Payment Method:'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: paymentMethods.map((method) {
                final isSelected = selectedPaymentMethod == method;
                return ChoiceChip(
                  label: Text(method),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        selectedPaymentMethod = method;
                        if (!method.contains('EVC') && !method.contains('Sahal') && !method.contains('Zaad')) {
                          phoneController.clear();
                        }
                      });
                    }
                  },
                );
              }).toList(),
            ),
            if (selectedPaymentMethod.contains('EVC') || 
                selectedPaymentMethod.contains('Sahal') || 
                selectedPaymentMethod.contains('Zaad')) ...[
              const SizedBox(height: 20),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'Enter number for confirmation',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
            if (selectedPaymentMethod == 'Pay Later (Deyn)' && selectedCustomer == null) ...[
              const SizedBox(height: 10),
              const Text(
                'Fadlan dooro macmiilka deynta loo qorayo.',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: (selectedPaymentMethod == 'Pay Later (Deyn)' && selectedCustomer == null) 
            ? null 
            : () async {
            final cartItems = ref.read(cartProvider);
            final currentUser = ref.read(authProvider);
            
            if (selectedPaymentMethod == 'Pay Later (Deyn)') {
              ref.read(customerProvider.notifier).addDebt(selectedCustomer!.id, widget.total);
            } else {
              final isCash = selectedPaymentMethod == 'Cash';
              ref.read(shiftProvider.notifier).recordSale(widget.total, isCash);
            }

            final sale = Sale(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              items: cartItems.map((item) => SaleItem(
                productId: item.product.id,
                productName: item.product.name,
                price: item.product.price,
                costPrice: item.product.costPrice,
                quantity: item.quantity,
              )).toList(),
              totalAmount: widget.total,
              paymentMethod: _getPaymentMethodEnum(selectedPaymentMethod),
              customerId: selectedCustomer?.id,
              customerName: selectedCustomer?.name,
              sellerId: currentUser?.id ?? 'unknown',
              branchId: currentUser?.branchId,
              timestamp: DateTime.now(),
            );
            ref.read(salesProvider.notifier).addSale(sale);
            
            // Sync to Firebase (Disabled for now - Only UI)
            /*
            FirebaseService.uploadSale(sale).catchError((e) {
              debugPrint("Failed to sync sale to Firebase: $e");
            });
            */

            for (final item in cartItems) {
              ref.read(productsProvider.notifier).reduceStock(item.product.id, item.quantity);
            }
            
            final settings = ref.read(settingsProvider);
            await ReceiptService.generateAndPrintReceipt(cartItems, widget.total, settings);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sale processed successfully!')),
              );
              ref.read(cartProvider.notifier).clearCart();
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: const Text('CONFIRM PAYMENT'),
        ),
      ],
    );
  }
}
