import 'package:hive/hive.dart';
import 'product.dart';

part 'sale.g.dart';

@HiveType(typeId: 1)
enum PaymentMethod {
  @HiveField(0)
  cash,
  @HiveField(1)
  evc,
  @HiveField(2)
  sahal,
  @HiveField(3)
  zaad,
  @HiveField(4)
  bank,
  @HiveField(5)
  debt
}

@HiveType(typeId: 2)
class SaleItem {
  @HiveField(0)
  final String productId;
  @HiveField(1)
  final String productName;
  @HiveField(2)
  final double price;
  @HiveField(3)
  final double costPrice;
  @HiveField(4)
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

@HiveType(typeId: 3)
class Sale {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final List<SaleItem> items;
  @HiveField(2)
  final double totalAmount;
  @HiveField(3)
  final PaymentMethod paymentMethod;
  @HiveField(4)
  final String? customerId;
  @HiveField(5)
  final String? customerName;
  @HiveField(6)
  final String sellerId;
  @HiveField(7)
  final String? branchId;
  @HiveField(8)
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
