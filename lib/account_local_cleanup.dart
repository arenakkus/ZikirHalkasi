import 'package:shared_preferences/shared_preferences.dart';

class AccountLocalCleanup {
  static Future<void> _remove(String uid, List<String> prefixes) async {
    if (uid.isEmpty) throw ArgumentError('Invalid account');
    final prefs = await SharedPreferences.getInstance();
    final keys = prefixes.map((prefix) => '$prefix$uid').toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
    await prefs.reload();
    if (keys.any(prefs.containsKey)) {
      throw StateError('Yerel hesap verisi temizlenemedi.');
    }
  }
  static Future<void> removeAccountData(String uid) =>
      _remove(uid, ['account_avatar_v1_']);
  static Future<void> removeAllScopedData(String uid) =>
      _remove(uid, ['account_avatar_v1_', 'private_prayers_account_v1_']);
}
