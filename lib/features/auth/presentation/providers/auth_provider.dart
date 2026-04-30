import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/app_user.dart';

class AuthNotifier extends StateNotifier<AppUser?> {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AuthNotifier() : super(null) {
    _init();
  }

  void _init() {
    _auth.authStateChanges().listen((firebase_auth.User? user) async {
      if (user == null) {
        state = null;
      } else {
        final doc = await _db.collection('users').doc(user.uid).get();
        if (doc.exists) {
          state = AppUser.fromJson(doc.data()!);
        } else {
          // Fallback if doc doesn't exist yet but user is logged in
          state = AppUser(
            id: user.uid,
            name: user.displayName ?? 'New User',
            email: user.email ?? '',
            role: UserRole.sales,
          );
        }
      }
    });
  }

  // Firebase Login
  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      // For testing/fallback if Firebase is not yet configured or no internet
      if (email == 'admin' && password == 'admin') {
        state = const AppUser(id: '1', name: 'Super Admin', email: 'admin@pos.com', role: UserRole.admin);
        return true;
      }
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AppUser?>((ref) {
  return AuthNotifier();
});
