import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/app_user.dart';

class UsersNotifier extends StateNotifier<List<AppUser>> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UsersNotifier() : super([]) {
    _fetchUsers();
  }

  void _fetchUsers() {
    _db.collection('users').snapshots().listen((snapshot) {
      state = snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList();
    });
  }

  Future<void> addUser(AppUser user, String password) async {
    try {
      // Create user in Firebase Auth without logging out current admin
      // We use a secondary app instance for this
      final FirebaseApp secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      final auth = FirebaseAuth.instanceFor(app: secondaryApp);
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: user.email,
        password: password,
      );

      final String uid = userCredential.user!.uid;
      
      // Update the user model with the real UID from Firebase Auth
      final newUser = AppUser(
        id: uid,
        name: user.name,
        email: user.email,
        role: user.role,
        branchId: user.branchId,
      );

      // Save to Firestore
      await _db.collection('users').doc(uid).set(newUser.toJson());
      
      // Clean up
      await secondaryApp.delete();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserRole(String userId, UserRole newRole) async {
    await _db.collection('users').doc(userId).update({
      'role': newRole.name,
    });
  }

  Future<void> deleteUser(String userId) async {
    await _db.collection('users').doc(userId).delete();
  }
}

final usersProvider = StateNotifierProvider<UsersNotifier, List<AppUser>>((ref) {
  return UsersNotifier();
});
