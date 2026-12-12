import 'weekly_device_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Account operations remain disabled until the privacy and safety review.
class AuthService {
  static const enabled = bool.fromEnvironment('ENABLE_REAL_AUTH', defaultValue: false);
  FirebaseAuth get _auth {
    if (!enabled) throw StateError('Gerçek üyelik henüz etkin değil.');
    return FirebaseAuth.instance;
  }

  Stream<User?> get changes => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> deleteEmptyAccount() async {
    final auth = _auth;
    final user = auth.currentUser;
    if (user == null) throw StateError('Oturum açılmamış.');
    // Only for isolated authentication tests, not production accounts.
    // Production deletion must also remove associated server data.
    const testDeletion = bool.fromEnvironment('ENABLE_TEST_ACCOUNT_DELETION');
    if (!testDeletion) throw StateError('Hesap silme altyapısı henüz tamamlanmadı.');
    await user.delete();
    await _google.signOut();
  }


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
    final user = _auth.currentUser;
    if (user != null) await user.getIdToken(true);
    return user?.emailVerified ?? false;
  }

  Future<void> resendVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  final GoogleSignIn _google = GoogleSignIn(
    serverClientId: '372231255460-e8k0090mbq5lf2ulm0i07sj1g5peen9b.apps.googleusercontent.com',
  );

  Future<UserCredential?> signInWithGoogle() async {
    final auth = _auth;
    final account = await _google.signIn();
    if (account == null) return null;
    final tokens = await account.authentication;
    if (tokens.idToken == null) {
      throw StateError('Google kimlik doğrulaması tamamlanamadı.');
    }
    return auth.signInWithCredential(GoogleAuthProvider.credential(
      idToken: tokens.idToken, accessToken: tokens.accessToken));
  }

  Future<void> signOut() async {
    if (WeeklyDeviceService.enabled) {
      await WeeklyDeviceService().change(false);
    }
    await _auth.signOut();
    await _google.signOut();
  }
}
