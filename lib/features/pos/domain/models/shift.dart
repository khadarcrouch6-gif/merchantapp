import 'package:hive/hive.dart';

part 'shift.g.dart';

@HiveType(typeId: 5)
enum ShiftStatus {
  @HiveField(0)
  open,
  @HiveField(1)
  closed,
  @HiveField(2)
  approved,
  @HiveField(3)
  rejected
}

@HiveType(typeId: 6)
class Shift {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String userName; // To display who worked the shift
  @HiveField(3)
  final String? branchId;
  @HiveField(4)
  final DateTime startTime;
  @HiveField(5)
  final DateTime? endTime;
  @HiveField(6)
  final double startingCash;
  @HiveField(7)
  final double? closingCash;
  @HiveField(8)
  final double totalSalesCash;
  @HiveField(9)
  final double totalSalesMobile;
  @HiveField(10)
  final ShiftStatus status;
  @HiveField(11)
  final String? approvedBy;
  @HiveField(12)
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
