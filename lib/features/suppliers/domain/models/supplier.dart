class Supplier {
  final String id;
  final String name;
  final String contactPerson;
  final String phone;
  final String email;
  final double balance; // Lacagta lagu leeyahay (Debt to Supplier)

  const Supplier({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.phone,
    this.email = '',
    this.balance = 0.0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'contactPerson': contactPerson,
    'phone': phone,
    'email': email,
    'balance': balance,
  };

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: json['id'],
    name: json['name'],
    contactPerson: json['contactPerson'],
    phone: json['phone'],
    email: json['email'] ?? '',
    balance: json['balance']?.toDouble() ?? 0.0,
  );

  Supplier copyWith({
    String? name,
    String? contactPerson,
    String? phone,
    String? email,
    double? balance,
  }) {
    return Supplier(
      id: this.id,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      balance: balance ?? this.balance,
    );
  }
}
