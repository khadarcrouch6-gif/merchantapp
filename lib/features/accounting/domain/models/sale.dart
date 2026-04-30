import '../../../../features/pos/presentation/providers/pos_provider.dart';

class Sale {
  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final double taxAmount;
  final String paymentMethod; // EVC Plus, Sahal, Cash, etc.
  final DateTime timestamp;
  final String cashierId;
  final String branchId;

  Sale({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.taxAmount,
    required this.paymentMethod,
    required this.timestamp,
    required this.cashierId,
    required this.branchId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((e) => {
      'productId': e.product.id,
      'productName': e.product.name,
      'quantity': e.quantity,
      'price': e.product.price,
    }).toList(),
    'totalAmount': totalAmount,
    'taxAmount': taxAmount,
    'paymentMethod': paymentMethod,
    'timestamp': timestamp.toIso8601String(),
    'cashierId': cashierId,
    'branchId': branchId,
  };
}
