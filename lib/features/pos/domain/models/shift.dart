enum ShiftStatus {
  open,
  closed,
  approved,
  rejected
}

class Shift {
  final String id;
  final String userId;
  final String userName; // To display who worked the shift
  final String? branchId;
  final DateTime startTime;
  final DateTime? endTime;
  final double startingCash;
  final double? closingCash;
  final double totalSalesCash;
  final double totalSalesMobile;
  final ShiftStatus status;
  final String? approvedBy;
  final String? notes;

  const Shift({
    required this.id,
    required this.userId,
    required this.userName,
    this.branchId,
    required this.startTime,
    this.endTime,
    required this.startingCash,
    this.closingCash,
    this.totalSalesCash = 0.0,
    this.totalSalesMobile = 0.0,
    this.status = ShiftStatus.open,
    this.approvedBy,
    this.notes,
  });

  bool get isOpen => status == ShiftStatus.open;

  double get expectedCash => startingCash + totalSalesCash;
  double get difference => (closingCash ?? 0) - expectedCash;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'userName': userName,
    'branchId': branchId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'startingCash': startingCash,
    'closingCash': closingCash,
    'totalSalesCash': totalSalesCash,
    'totalSalesMobile': totalSalesMobile,
    'status': status.name,
    'approvedBy': approvedBy,
    'notes': notes,
  };

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
    id: json['id'],
    userId: json['userId'],
    userName: json['userName'] ?? 'Unknown',
    branchId: json['branchId'],
    startTime: DateTime.parse(json['startTime']),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    startingCash: json['startingCash'].toDouble(),
    closingCash: json['closingCash']?.toDouble(),
    totalSalesCash: json['totalSalesCash'].toDouble(),
    totalSalesMobile: json['totalSalesMobile'].toDouble(),
    status: ShiftStatus.values.byName(json['status'] ?? 'open'),
    approvedBy: json['approvedBy'],
    notes: json['notes'],
  );

  Shift copyWith({
    DateTime? endTime,
    double? closingCash,
    double? totalSalesCash,
    double? totalSalesMobile,
    ShiftStatus? status,
    String? approvedBy,
    String? notes,
  }) {
    return Shift(
      id: this.id,
      userId: this.userId,
      userName: this.userName,
      branchId: this.branchId,
      startTime: this.startTime,
      endTime: endTime ?? this.endTime,
      startingCash: this.startingCash,
      closingCash: closingCash ?? this.closingCash,
      totalSalesCash: totalSalesCash ?? this.totalSalesCash,
      totalSalesMobile: totalSalesMobile ?? this.totalSalesMobile,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      notes: notes ?? this.notes,
    );
  }
}
