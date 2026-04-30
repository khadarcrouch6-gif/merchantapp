enum ExpenseCategory {
  rent,
  utilities, // Korontada/Biyaha
  salary,
  food,
  transport,
  other
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? branchId;
  final String recordedBy;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.branchId,
    required this.recordedBy,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category.name,
    'date': date.toIso8601String(),
    'branchId': branchId,
    'recordedBy': recordedBy,
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'],
    title: json['title'],
    amount: json['amount'].toDouble(),
    category: ExpenseCategory.values.byName(json['category']),
    date: DateTime.parse(json['date']),
    branchId: json['branchId'],
    recordedBy: json['recordedBy'],
  );
}
