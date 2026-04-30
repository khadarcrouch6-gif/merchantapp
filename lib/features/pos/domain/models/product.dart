import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String category;
  @HiveField(3)
  final double price; // Selling Price
  @HiveField(4)
  final double costPrice; // Qiimaha ay ku timid
  @HiveField(5)
  final int stock;
  @HiveField(6)
  final int minStockLevel; // Stock alert threshold
  @HiveField(7)
  final String? barcode;
  @HiveField(8)
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.costPrice,
    required this.stock,
    this.minStockLevel = 5, // Default alert at 5 items
    this.barcode,
    this.imageUrl,
  });

  bool get isLowStock => stock <= minStockLevel;
  bool get isOutOfStock => stock <= 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'price': price,
    'costPrice': costPrice,
    'stock': stock,
    'minStockLevel': minStockLevel,
    'barcode': barcode,
    'imageUrl': imageUrl,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    category: json['category'],
    price: json['price'].toDouble(),
    costPrice: json['costPrice']?.toDouble() ?? (json['price'].toDouble() * 0.8), // Fallback
    stock: json['stock'],
    minStockLevel: json['minStockLevel'] ?? 5,
    barcode: json['barcode'],
    imageUrl: json['imageUrl'],
  );

  Product copyWith({
    String? name,
    String? category,
    double? price,
    double? costPrice,
    int? stock,
    int? minStockLevel,
    String? barcode,
    String? imageUrl,
  }) {
    return Product(
      id: this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      stock: stock ?? this.stock,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
