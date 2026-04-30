import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'providers/pos_provider.dart';
import 'providers/shift_provider.dart';
import 'widgets/shift_dialogs.dart';
import '../domain/models/product.dart';
import 'widgets/checkout_dialog.dart';
import 'widgets/barcode_scanner_widget.dart';

class PosScreen extends ConsumerWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final shift = ref.watch(shiftProvider);
    
    final isDesktop = MediaQuery.of(context).size.width > 900;

    // Haddii uusan shift furanayn, tus badanka lagu furayo
    if (shift == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('POS System')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_clock, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Ma jiro Shift furan hadda.', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (context) => const OpenShiftDialog(),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text('FUR SHIFT CUSUB (OPEN SHIFT)'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('POS System'),
        actions: [
          Chip(
            label: Text('Shift: \$${shift.totalSalesCash + shift.totalSalesMobile}'),
            backgroundColor: Colors.green.withOpacity(0.1),
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: 'Xir Shift-ka',
            onPressed: () => showDialog(
              context: context,
              builder: (context) => const CloseShiftDialog(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: isDesktop 
        ? Row(
            children: [
              Expanded(
                flex: 3,
                child: _ProductGrid(products: products, onProductTap: cartNotifier.addToCart),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 2,
                child: _CartPanel(cart: cart, notifier: cartNotifier),
              ),
            ],
          )
        : Column(
            children: [
              Expanded(
                child: _ProductGrid(products: products, onProductTap: cartNotifier.addToCart),
              ),
              _MobileCartSummary(cart: cart),
            ],
          ),
    );
  }
}

class _ProductGrid extends ConsumerWidget {
  final List<Product> products;
  final Function(Product) onProductTap;

  const _ProductGrid({required this.products, required this.onProductTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController searchController = TextEditingController();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: searchController,
            onSubmitted: (value) {
              if (value.isEmpty) return;
              try {
                // Isku day in lagu raadiyo Barcode marka hore
                final product = products.firstWhere(
                  (p) => p.barcode == value || p.name.toLowerCase() == value.toLowerCase(),
                  orElse: () => products.firstWhere(
                    (p) => p.name.toLowerCase().contains(value.toLowerCase()),
                  ),
                );
                onProductTap(product);
                searchController.clear();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alaabtaan lama helin!')),
                );
              }
            },
            decoration: InputDecoration(
              hintText: 'Search products or scan barcode...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () async {
                  final String? code = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BarcodeScannerWidget()),
                  );

                  if (code != null && context.mounted) {
                    try {
                      final product = products.firstWhere((p) => p.barcode == code);
                      onProductTap(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Lagu daray: ${product.name}'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Barcode-ka ($code) lama helin!')),
                      );
                    }
                  }
                },
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 : (MediaQuery.of(context).size.width > 600 ? 3 : 2),
              childAspectRatio: 0.8,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final isLowStock = product.stock <= product.minStockLevel;

              return Card(
                clipBehavior: Clip.antiAlias,
                color: product.stock <= 0 ? Colors.red[50] : (isLowStock ? Colors.orange[50] : null),
                child: InkWell(
                  onTap: product.stock > 0 ? () => onProductTap(product) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Container(
                              color: Colors.grey[200],
                              child: const Center(child: Icon(Icons.image, size: 48, color: Colors.grey)),
                            ),
                            if (isLowStock)
                              Positioned(
                                top: 5,
                                right: 5,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(4)),
                                  child: const Icon(Icons.warning, size: 16, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: product.stock <= 0 ? TextDecoration.lineThrough : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text('\$${product.price.toStringAsFixed(2)}', 
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                            Text(
                              product.stock <= 0 ? 'Out of Stock' : 'Stock: ${product.stock}', 
                              style: TextStyle(
                                fontSize: 12,
                                color: product.stock <= 0 ? Colors.red : (isLowStock ? Colors.orange : Colors.grey[600]),
                                fontWeight: isLowStock ? FontWeight.bold : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CartPanel extends StatelessWidget {
  final List<CartItem> cart;
  final CartNotifier notifier;

  const _CartPanel({required this.cart, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.surfaceVariant,
          child: const Row(
            children: [
              Icon(Icons.shopping_cart),
              SizedBox(width: 8),
              Text('Current Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Expanded(
          child: cart.isEmpty
            ? const Center(child: Text('Cart is empty'))
            : ListView.separated(
                itemCount: cart.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = cart[index];
                  return ListTile(
                    title: Text(item.product.name),
                    subtitle: Text('\$${item.product.price} x ${item.quantity}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => notifier.updateQuantity(item.product.id, -1),
                        ),
                        Text('${item.quantity}', style: const TextStyle(fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => notifier.updateQuantity(item.product.id, 1),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => notifier.removeFromCart(item.product.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
        ),
        _CartSummary(cart: cart, notifier: notifier),
      ],
    );
  }
}

class _CartSummary extends StatelessWidget {
  final List<CartItem> cart;
  final CartNotifier notifier;

  const _CartSummary({required this.cart, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final subtotal = notifier.subtotal;
    const tax = 0.0; // Implement VAT logic

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal:'),
              Text('\$${subtotal.toStringAsFixed(2)}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('\$${(subtotal + tax).toStringAsFixed(2)}', 
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: cart.isEmpty ? null : () => notifier.clearCart(),
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: cart.isEmpty ? null : () {
                    showDialog(
                      context: context,
                      builder: (context) => CheckoutDialog(total: subtotal + tax),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: const Text('PAY NOW'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileCartSummary extends StatelessWidget {
  final List<CartItem> cart;

  const _MobileCartSummary({required this.cart});

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) return const SizedBox.shrink();

    final total = cart.fold(0.0, (sum, item) => sum + item.total);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${cart.length} Items', style: Theme.of(context).textTheme.bodySmall),
              Text('Total: \$${total.toStringAsFixed(2)}', 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () {
              // Show cart bottom sheet or navigate to checkout
            },
            icon: const Icon(Icons.shopping_cart_checkout),
            label: const Text('Checkout'),
          ),
        ],
      ),
    );
  }
}
