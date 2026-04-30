import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../domain/models/customer.dart';

class CustomerNotifier extends StateNotifier<List<Customer>> {
  final Box<Customer> _box;

  CustomerNotifier(this._box) : super([]) {
    _loadCustomers();
  }

  void _loadCustomers() {
    if (_box.isEmpty) {
      _box.addAll(_dummyCustomers);
    }
    state = _box.values.toList();
  }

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
    _box.put(customer.id, customer);
    state = _box.values.toList();
  }

  void updateCustomer(Customer customer) {
    _box.put(customer.id, customer);
    state = _box.values.toList();
  }

  void addDebt(String customerId, double amount) {
    final customer = _box.get(customerId);
    if (customer != null) {
      final updated = customer.copyWith(debt: customer.debt + amount);
      updateCustomer(updated);
    }
  }

  void payDebt(String customerId, double amount) {
    final customer = _box.get(customerId);
    if (customer != null) {
      final updated = customer.copyWith(debt: (customer.debt - amount).clamp(0, double.infinity));
      updateCustomer(updated);
    }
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
  final box = Hive.box<Customer>('customers');
  return CustomerNotifier(box);
});
