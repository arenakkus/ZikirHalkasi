import 'package:shared_preferences/shared_preferences.dart';

class AccountLocalCleanup {
  static Future<void> removeAccountData(String uid) async {
    if (uid.isEmpty) throw ArgumentError('Invalid account');
    final prefs = await SharedPreferences.getInstance();
    final key = 'account_avatar_v1_$uid';
    await prefs.remove(key);
    await prefs.reload();
    if (prefs.containsKey(key)) {
      throw StateError('Yerel profil verisi temizlenemedi.');
    }
  }
}
