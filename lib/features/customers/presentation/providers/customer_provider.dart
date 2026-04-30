import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/customer.dart';

class CustomerNotifier extends StateNotifier<List<Customer>> {
  CustomerNotifier() : super(_dummyCustomers);

  static final List<Customer> _dummyCustomers = [
    Customer(
      id: '1',
      name: 'Ahmed Mohamed',
      phone: '252615123456',
      loyaltyPoints: 150,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    Customer(
      id: '2',
      name: 'Fartun Ali',
      phone: '252615987654',
      loyaltyPoints: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  void addCustomer(Customer customer) {
    state = [...state, customer];
  }

  void updateCustomer(Customer customer) {
    state = [
      for (final c in state)
        if (c.id == customer.id) customer else c
    ];
  }

  void addDebt(String customerId, double amount) {
    state = [
      for (final c in state)
        if (c.id == customerId) c.copyWith(debt: c.debt + amount) else c
    ];
  }

  void payDebt(String customerId, double amount) {
    state = [
      for (final c in state)
        if (c.id == customerId) c.copyWith(debt: (c.debt - amount).clamp(0, double.infinity)) else c
    ];
  }

  Customer? findByPhone(String phone) {
    try {
      return state.firstWhere((c) => c.phone == phone);
    } catch (_) {
      return null;
    }
  }
}

final customerProvider = StateNotifierProvider<CustomerNotifier, List<Customer>>((ref) {
  return CustomerNotifier();
});
