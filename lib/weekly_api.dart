import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';

class WeeklyApi {
  static const enabled = bool.fromEnvironment('ENABLE_WEEKLY_API');
  static const endpoint = String.fromEnvironment('WEEKLY_API_URL');

  static const v2Enabled = bool.fromEnvironment('ENABLE_WEEKLY_V2');
  static const v2Endpoint = String.fromEnvironment('WEEKLY_V2_API_URL');

  Future<Map<String, dynamic>> submitV2(String groupId, String operationId,
      Map<String, dynamic> command) async {
    if (!v2Enabled) throw StateError('V2 bağlantısı kapalı.');
    return _submit(v2Endpoint, groupId, operationId, command);
  }

  Future<Map<String, dynamic>> submit(String groupId, String operationId,
      Map<String, dynamic> command) async {
    if (v2Enabled) {
      const supported = {'myGroups', 'directory', 'myTasks', 'read', 'adminRead',
        'createGroup', 'joinPublic', 'joinInvite', 'invite',
        'managementMembers', 'leaveGroup', 'transferOwner', 'respondOwnerOffer',
        'respond', 'claimCuz', 'completeCuz', 'claimZikr', 'completeZikr', 'prayer'};
      if (!supported.contains(command['type'])) {
        throw StateError('V2 işlem bağlantısı henüz hazır değil.');
      }
      if ((command['type'] == 'respond' && command['weekId'] == null) ||
          (command['type'] == 'prayer' && command['intentionId'] == null)) {
        throw StateError('V2 görev bilgisi eksik.');
      }
      return submitV2(groupId, operationId, command);
    }
    return _submit(endpoint, groupId, operationId, command);
  }

  Future<Map<String, dynamic>> _submit(String address, String groupId,
      String operationId, Map<String, dynamic> command) async {
    final uri = Uri.tryParse(address);
    final user = FirebaseAuth.instance.currentUser;
    if (!enabled || uri == null || uri.scheme != 'https' ||
        uri.host.isEmpty || uri.userInfo.isNotEmpty ||
        user == null || !user.emailVerified) {
      throw StateError('Haftalık bağlantı kullanılamıyor.');
    }
    final token = await user.getIdToken();
    if (token == null) throw StateError('Oturum doğrulanamadı.');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.postUrl(uri).timeout(const Duration(seconds: 15));
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.write(jsonEncode({'groupId': groupId,
        'operationId': operationId, 'command': command}));
      final response = await request.close().timeout(const Duration(seconds: 20));
      final body = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw StateError('İşlem kabul edilmedi.');
      }
      return Map<String, dynamic>.from(jsonDecode(body) as Map);
    } finally {
      client.close(force: true);
    }
  }
}
