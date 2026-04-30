import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/supplier.dart';

class SupplierNotifier extends StateNotifier<List<Supplier>> {
  SupplierNotifier() : super(_initialSuppliers);

  static final List<Supplier> _initialSuppliers = [
    const Supplier(id: 'S1', name: 'Hormuud Global', contactPerson: 'Abdi Ali', phone: '615000000', balance: 500.0),
    const Supplier(id: 'S2', name: 'Somali Dairy', contactPerson: 'Halima Farah', phone: '616000000', balance: 0.0),
  ];

  void addSupplier(Supplier supplier) {
    state = [...state, supplier];
  }

  void updateSupplier(Supplier supplier) {
    state = [
      for (final s in state)
        if (s.id == supplier.id) supplier else s
    ];
  }

  void deleteSupplier(String id) {
    state = state.where((s) => s.id != id).toList();
  }

  void addPurchaseToBalance(String supplierId, double amount) {
    state = [
      for (final s in state)
        if (s.id == supplierId) s.copyWith(balance: s.balance + amount) else s
    ];
  }

  void paySupplier(String supplierId, double amount) {
    state = [
      for (final s in state)
        if (s.id == supplierId) s.copyWith(balance: (s.balance - amount).clamp(0, double.infinity)) else s
    ];
  }
}

final supplierProvider = StateNotifierProvider<SupplierNotifier, List<Supplier>>((ref) {
  return SupplierNotifier();
});
