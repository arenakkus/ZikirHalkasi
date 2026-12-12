import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class ProfileService {
  DocumentReference<Map<String, dynamic>> get _profile {
    if (!AuthService.enabled) throw StateError('Üyelik henüz etkin değil.');
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !user.emailVerified) {
      throw StateError('Doğrulanmış hesap gerekli.');
    }
    return FirebaseFirestore.instance.collection('profiles').doc(user.uid);
  }

  Future<Map<String, dynamic>?> read() async => (await _profile.get()).data();

  Future<void> saveNickname(String nickname) async {
    final value = nickname.trim();
    if (value.isEmpty || value.length > 30) {
      throw ArgumentError('Kullanıcı adı 1–30 karakter olmalıdır.');
    }
    await _profile.set({
      'nickname': value,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteProfile() => _profile.delete();
}
