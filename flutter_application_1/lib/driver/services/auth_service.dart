import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Current user ──
  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────────
  // SIGN UP — creates account + sends OTP email
  // ─────────────────────────────────────────────
  static Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required Function(String error) onError,
  }) async {
    try {
      // Create the account
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user!;

      // Send email verification (this is the OTP equivalent)
      await user.sendEmailVerification();

      // Save driver profile to Firestore immediately
      await _saveDriverProfile(
        uid: user.uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      print('SIGNUP ERROR: ${e.code} — ${e.message}');
      onError(_getFriendlyError(e.code));
      return false;
    } catch (e) {
      print('UNKNOWN ERROR: $e');
      onError('Something went wrong. Please try again.');
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // CHECK — if email is verified
  // ─────────────────────────────────────────────
  static Future<bool> checkEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    // Reload user to get latest verification status
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  // ─────────────────────────────────────────────
  // RESEND verification email
  // ─────────────────────────────────────────────
  static Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // ─────────────────────────────────────────────
  // SIGN IN
  // ─────────────────────────────────────────────
  static Future<bool> signInWithEmail({
    required String email,
    required String password,
    required Function(String error) onError,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if email is verified
      if (!result.user!.emailVerified) {
        // Resend verification email
        await result.user!.sendEmailVerification();
        onError(
          'Please verify your email first. We sent a new verification link.',
        );
        await _auth.signOut();
        return false;
      }

      return true;
    } on FirebaseAuthException catch (e) {
      print('LOGIN ERROR: ${e.code} — ${e.message}');
      onError(_getFriendlyError(e.code));
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // FORGOT PASSWORD
  // ─────────────────────────────────────────────
  static Future<bool> sendPasswordResetEmail({
    required String email,
    required Function(String error) onError,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on FirebaseAuthException catch (e) {
      onError(_getFriendlyError(e.code));
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // SIGN OUT
  // ─────────────────────────────────────────────
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // ─────────────────────────────────────────────
  // FIRESTORE — Save driver profile
  // ─────────────────────────────────────────────
  static Future<void> _saveDriverProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
  }) async {
    await _db.collection('drivers').doc(uid).set({
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': '$firstName $lastName',
      'email': email,
      'phone': phone ?? '',
      'isOnline': false,
      'isVerified': false,
      'isEmailVerified': false,
      'rating': 0.0,
      'totalTrips': 0,
      'latitude': 0.0,
      'longitude': 0.0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('✅ Driver saved to Firestore: $uid');
  }

  // ─────────────────────────────────────────────
  // FIRESTORE — Update email verified status
  // ─────────────────────────────────────────────
  static Future<void> updateEmailVerified() async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _db.collection('drivers').doc(uid).update({'isEmailVerified': true});
    print('✅ Email verified updated in Firestore');
  }

  // ─────────────────────────────────────────────
  // FIRESTORE — Get driver profile
  // ─────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getDriverProfile() async {
    final uid = currentUser?.uid;
    if (uid == null) return null;
    final doc = await _db.collection('drivers').doc(uid).get();
    return doc.data();
  }

  // ─────────────────────────────────────────────
  // CHECK — profile complete
  // ─────────────────────────────────────────────
  static Future<bool> isProfileComplete() async {
    final profile = await getDriverProfile();
    return profile != null;
  }

  // ─────────────────────────────────────────────
  // HELPER — friendly errors
  // ─────────────────────────────────────────────
  static String _getFriendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 8 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
