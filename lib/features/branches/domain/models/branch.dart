class Branch {
  final String id;
  final String name;
  final String location;
  final String phone;
  final bool isActive;

  const Branch({
    required this.id,
    required this.name,
    required this.location,
    required this.phone,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'phone': phone,
    'isActive': isActive,
  };

  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
    id: json['id'],
    name: json['name'],
    location: json['location'],
    phone: json['phone'],
    isActive: json['isActive'] ?? true,
  );

  Branch copyWith({
    String? name,
    String? location,
    String? phone,
    bool? isActive,
  }) {
    return Branch(
      id: this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
    );
  }
}
