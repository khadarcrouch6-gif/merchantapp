enum AuditAction {
  create,
  update,
  delete,
  priceChange,
  stockIn,
  login,
  logout
}

class AuditLog {
  final String id;
  final String userId;
  final String userName;
  final String? branchId;
  final AuditAction action;
  final String resource; // e.g., "Product: Camel Milk"
  final String details; // e.g., "Changed price from $1.5 to $2.0"
  final DateTime timestamp;

  const AuditLog({
    required this.id,
    required this.userId,
    required this.userName,
    this.branchId,
    required this.action,
    required this.resource,
    required this.details,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'userName': userName,
    'branchId': branchId,
    'action': action.name,
    'resource': resource,
    'details': details,
    'timestamp': timestamp.toIso8601String(),
  };

  factory AuditLog.fromJson(Map<String, dynamic> json) => AuditLog(
    id: json['id'],
    userId: json['userId'],
    userName: json['userName'],
    branchId: json['branchId'],
    action: AuditAction.values.byName(json['action']),
    resource: json['resource'],
    details: json['details'],
    timestamp: DateTime.parse(json['timestamp']),
  );
}
