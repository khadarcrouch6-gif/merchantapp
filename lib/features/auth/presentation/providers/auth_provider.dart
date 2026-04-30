import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/app_user.dart';

class AuthNotifier extends StateNotifier<AppUser?> {
  AuthNotifier() : super(null) {
    _init();
  }

  void _init() {
    // Mocking a logged-in user for UI testing
    state = const AppUser(
      id: '1', 
      name: 'Super Admin', 
      email: 'admin@pos.com', 
      role: UserRole.admin,
      branchId: 'B1'
    );
  }

  Future<bool> login(String email, String password) async {
    // Simple mock login logic
    if (email.isNotEmpty && password.isNotEmpty) {
      state = AppUser(
        id: '1', 
        name: 'Super Admin', 
        email: email, 
        role: UserRole.admin,
        branchId: 'B1'
      );
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AppUser?>((ref) {
  return AuthNotifier();
});
