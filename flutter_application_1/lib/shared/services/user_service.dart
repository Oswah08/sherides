import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  UserService._privateConstructor();
  static final UserService instance = UserService._privateConstructor();

  String? _uid;
  String? _email;
  String? _name;
  String? _role;

  String? get uid => _uid;
  String? get email => _email;
  String? get name => _name;
  String? get role => _role;

  void setUser({
    required String uid,
    String? email,
    String? name,
    String? role,
  }) {
    _uid = uid;
    _email = email;
    _name = name;
    _role = role;
  }

  void clearUser() {
    _uid = null;
    _email = null;
    _name = null;
    _role = null;
  }

  bool get isLoggedIn => _uid != null;

  // ── Save role to Firestore ──
  Future<void> saveRole(String role) async {
    _role = role;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'role': role,
    }, SetOptions(merge: true));
  }
}
