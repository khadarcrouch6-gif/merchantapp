import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/app_user.dart';

class UsersNotifier extends StateNotifier<List<AppUser>> {
  UsersNotifier() : super(_initialUsers);

  static final List<AppUser> _initialUsers = [
    const AppUser(id: '1', name: 'Super Admin', email: 'admin@pos.com', role: UserRole.admin),
    const AppUser(id: '2', name: 'Branch Manager', email: 'manager@pos.com', role: UserRole.manager, branchId: 'B1'),
    const AppUser(id: '3', name: 'Cashier User', email: 'cashier@pos.com', role: UserRole.sales, branchId: 'B1'),
  ];

  Future<void> addUser(AppUser user, String password) async {
    state = [...state, user];
  }

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    state = [
      for (final user in state)
        if (user.id == userId)
          AppUser(
            id: user.id,
            name: user.name,
            email: user.email,
            role: newRole,
            branchId: user.branchId,
          )
        else
          user
    ];
  }

  Future<void> deleteUser(String userId) async {
    state = state.where((u) => u.id != userId).toList();
  }
}

final usersProvider = StateNotifierProvider<UsersNotifier, List<AppUser>>((ref) {
  return UsersNotifier();
});
