import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/category.dart';

class CategoryNotifier extends StateNotifier<List<Category>> {
  CategoryNotifier() : super(_initialCategories);

  static final List<Category> _initialCategories = [
    const Category(id: '1', name: 'Dairy', description: 'Milk, Cheese, and more'),
    const Category(id: '2', name: 'Grains', description: 'Rice, Pasta, Flour'),
    const Category(id: '3', name: 'Grocery', description: 'General items'),
    const Category(id: '4', name: 'Electronics', description: 'Phones, Chargers'),
  ];

  void addCategory(Category category) {
    state = [...state, category];
  }

  void updateCategory(Category category) {
    state = [
      for (final c in state)
        if (c.id == category.id) category else c
    ];
  }

  void deleteCategory(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}

final categoryProvider = StateNotifierProvider<CategoryNotifier, List<Category>>((ref) {
  return CategoryNotifier();
});
