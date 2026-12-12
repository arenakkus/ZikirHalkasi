import 'dart:convert';
import 'dart:io';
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
    final endpoint = Uri.tryParse(const String.fromEnvironment('MEDIA_ADMIN_URL'));
    if (endpoint == null || endpoint.scheme != 'https' || endpoint.host.isEmpty) {
      throw StateError('Yönetim sunucusu henüz yapılandırılmadı.');
    }
    final token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
    if (token == null) throw StateError('Oturum gerekli.');
    final payload = {
      'photosEnabled': photosEnabled,
      'videosEnabled': videosEnabled,
      'downloadsEnabled': downloadsEnabled,
      'photoMaxBytes': photoMaxBytes,
      'videoMaxBytes': videoMaxBytes,
      'videoMaxSeconds': videoMaxSeconds,
      'dailyLimit': dailyLimit,
      };
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.postUrl(endpoint);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(payload));
      final response = await request.close().timeout(const Duration(seconds: 15));
      await response.drain<void>().timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw StateError('Ayarlar kaydedilemedi.');
    } finally { client.close(force: true); }
  }

  Future<void> emergencyStop() => save(
    photosEnabled: false, videosEnabled: false, downloadsEnabled: false,
    photoMaxBytes: 307200, videoMaxBytes: 2097152,
    videoMaxSeconds: 15, dailyLimit: 0,
  );
}
