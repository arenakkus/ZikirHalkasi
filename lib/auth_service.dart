import 'package:firebase_auth/firebase_auth.dart';

/// Account operations remain disabled until the privacy and safety review.
class AuthService {
  static const enabled = bool.fromEnvironment('ENABLE_REAL_AUTH', defaultValue: false);
  FirebaseAuth get _auth {
    if (!enabled) throw StateError('Gerçek üyelik henüz etkin değil.');
    return FirebaseAuth.instance;
  }

  Stream<User?> get changes => _auth.authStateChanges();

  Future<UserCredential> register(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: password);
    await result.user?.sendEmailVerification();
    return result;
  }

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<bool> refreshVerification() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> resendVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<void> signOut() => _auth.signOut();
}
