import 'product.dart';

enum PaymentMethod {
  cash,
  evc,
  sahal,
  zaad,
  bank,
  debt
}

class SaleItem {
  final String productId;
  final String productName;
  final double price;
  final double costPrice;
  final int quantity;

  SaleItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.costPrice,
    required this.quantity,
  });

  double get total => price * quantity;
  double get totalCost => costPrice * quantity;
  double get profit => total - totalCost;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'costPrice': costPrice,
    'quantity': quantity,
  };

  factory SaleItem.fromJson(Map<String, dynamic> json) => SaleItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'].toDouble(),
    costPrice: json['costPrice']?.toDouble() ?? 0.0,
    quantity: json['quantity'],
  );
}

class Sale {
  final String id;
  final List<SaleItem> items;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final String? customerId;
  final String? customerName;
  final String sellerId;
  final String? branchId;
  final DateTime timestamp;

  Sale({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    this.customerId,
    this.customerName,
    required this.sellerId,
    this.branchId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((i) => i.toJson()).toList(),
    'totalAmount': totalAmount,
    'paymentMethod': paymentMethod.name,
    'customerId': customerId,
    'customerName': customerName,
    'sellerId': sellerId,
    'branchId': branchId,
    'timestamp': timestamp.toIso8601String(),
  };

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
    id: json['id'],
    items: (json['items'] as List).map((i) => SaleItem.fromJson(i)).toList(),
    totalAmount: json['totalAmount'].toDouble(),
    paymentMethod: PaymentMethod.values.byName(json['paymentMethod']),
    customerId: json['customerId'],
    customerName: json['customerName'],
    sellerId: json['sellerId'],
    branchId: json['branchId'],
    timestamp: DateTime.parse(json['timestamp']),
  );
}
