enum UserRole {
  admin,
  manager,
  sales
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? branchId; // Haddii uu yahay Manager ama Sales, waa inuu branch leeyahay

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.branchId,
  });

  // Hubinta xuquuqda (Permissions)
  bool get isAdmin => role == UserRole.admin;
  bool get isManager => role == UserRole.manager || role == UserRole.admin;
  bool get isSales => role == UserRole.sales;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.name,
    'branchId': branchId,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    role: UserRole.values.byName(json['role']),
    branchId: json['branchId'],
  );
}
