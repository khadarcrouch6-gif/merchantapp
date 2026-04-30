class Customer {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final double loyaltyPoints;
  final double debt;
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
