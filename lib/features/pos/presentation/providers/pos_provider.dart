import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../domain/models/product.dart';

class ProductsNotifier extends StateNotifier<List<Product>> {
  final Box<Product> _box;

  ProductsNotifier(this._box) : super([]) {
    _loadProducts();
  }

  void _loadProducts() {
    if (_box.isEmpty) {
      _box.addAll(_initialProducts);
    }
    state = _box.values.toList();
  }

  static final List<Product> _initialProducts = [
    const Product(id: '1', name: 'Camel Milk 1L', category: 'Dairy', price: 1.5, costPrice: 1.1, stock: 50, barcode: '600123'),
    const Product(id: '2', name: 'Rice 5kg', category: 'Grains', price: 5.0, costPrice: 4.2, stock: 100, barcode: '600456'),
    const Product(id: '3', name: 'Pasta 500g', category: 'Grains', price: 0.8, costPrice: 0.5, stock: 200, barcode: '600789'),
    const Product(id: '4', name: 'Cooking Oil 3L', category: 'Grocery', price: 6.5, costPrice: 5.8, stock: 30, barcode: '600321'),
    const Product(id: '5', name: 'Sugar 1kg', category: 'Grocery', price: 1.2, costPrice: 0.9, stock: 150, barcode: '600654'),
    const Product(id: '6', name: 'Tea Leaves', category: 'Grocery', price: 2.0, costPrice: 1.5, stock: 80, barcode: '600987'),
  ];

  void addProduct(Product product) {
    _box.put(product.id, product);
    state = _box.values.toList();
  }

  void updateProduct(Product product) {
    _box.put(product.id, product);
    state = _box.values.toList();
  }

  void deleteProduct(String id) {
    _box.delete(id);
    state = _box.values.toList();
  }

  void reduceStock(String productId, int quantity) {
    final product = _box.get(productId);
    if (product != null) {
      final updated = product.copyWith(stock: (product.stock - quantity).clamp(0, 9999));
      updateProduct(updated);
    }
  }
}

final productsProvider = StateNotifierProvider<ProductsNotifier, List<Product>>((ref) {
  final box = Hive.box<Product>('products');
  return ProductsNotifier(box);
});

class CartItem {
  final Product product;
  final int quantity;

  CartItem({required this.product, required this.quantity});

  double get total => product.price * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addToCart(Product product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);
    if (existingIndex != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            state[i].copyWith(quantity: state[i].quantity + 1)
          else
            state[i]
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

  void removeFromCart(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void updateQuantity(String productId, int delta) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: (item.quantity + delta).clamp(1, 999))
        else
          item
    ];
  }

  void clearCart() => state = [];

  double get subtotal => state.fold(0, (sum, item) => sum + item.total);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});
