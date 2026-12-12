import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class MediaSettingsService {
  DocumentReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection('settings').doc('media');

  Future<void> _requireAdmin() async {
    if (!AuthService.enabled) throw StateError('Yönetim henüz etkin değil.');
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Oturum gerekli.');
    final token = await user.getIdTokenResult(true);
    if (token.claims?['admin'] != true ||
        token.claims?['email_verified'] != true) {
      throw StateError('Yönetici yetkisi gerekli.');
    }
  }

  Future<Map<String, dynamic>?> readForAdmin() async {
    await _requireAdmin();
    return (await _ref.get(const GetOptions(source: Source.server))).data();
  }

  Future<void> save({
    required bool photosEnabled,
    required bool videosEnabled,
    required bool downloadsEnabled,
    required int photoMaxBytes,
    required int videoMaxBytes,
    required int videoMaxSeconds,
    required int dailyLimit,
  }) async {
    await _requireAdmin();
    if (photoMaxBytes < 1024 || photoMaxBytes > 512000 ||
        videoMaxBytes < 1024 || videoMaxBytes > 2097152 ||
        videoMaxSeconds < 1 || videoMaxSeconds > 30 ||
        dailyLimit < 0 || dailyLimit > 20) {
      throw ArgumentError('Medya limitleri geçersiz.');
    }
    await _ref.set({
      'photosEnabled': photosEnabled,
      'videosEnabled': videosEnabled,
      'downloadsEnabled': downloadsEnabled,
      'photoMaxBytes': photoMaxBytes,
      'videoMaxBytes': videoMaxBytes,
      'videoMaxSeconds': videoMaxSeconds,
      'dailyLimit': dailyLimit,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> emergencyStop() => save(
    photosEnabled: false, videosEnabled: false, downloadsEnabled: false,
    photoMaxBytes: 307200, videoMaxBytes: 2097152,
    videoMaxSeconds: 15, dailyLimit: 0,
  );
}
