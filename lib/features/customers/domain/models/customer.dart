import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 4)
class Customer {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String phone;
  @HiveField(3)
  final String? email;
  @HiveField(4)
  final double loyaltyPoints;
  @HiveField(5)
  final double debt;
  @HiveField(6)
  final DateTime createdAt;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.loyaltyPoints = 0,
    this.debt = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'loyaltyPoints': loyaltyPoints,
    'debt': debt,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'],
    name: json['name'],
    phone: json['phone'],
    email: json['email'],
    loyaltyPoints: (json['loyaltyPoints'] ?? 0).toDouble(),
    debt: (json['debt'] ?? 0).toDouble(),
    createdAt: DateTime.parse(json['createdAt']),
  );

  Customer copyWith({
    String? name,
    String? phone,
    String? email,
    double? loyaltyPoints,
    double? debt,
  }) {
    return Customer(
      id: this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      debt: debt ?? this.debt,
      createdAt: this.createdAt,
    );
  }
}
