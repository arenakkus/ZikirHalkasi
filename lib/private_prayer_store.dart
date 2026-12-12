import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class PrivatePrayerStore {
  static String? currentUid() => AuthService.enabled ? FirebaseAuth.instance.currentUser?.uid : null;
  final String? uid = currentUid();
  String get _key => uid == null ? 'private_prayers_v1' : 'private_prayers_account_v1_$uid';
  void checkAccount() {
    if (uid != currentUid()) throw StateError('Hesap değişti.');
  }
  Future<List<Map<String, dynamic>>> read() async {
    checkAccount();
    final prefs = await SharedPreferences.getInstance();
    checkAccount();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  Future<void> save(List<Map<String, dynamic>> prayers) async {
    checkAccount();
    final prefs = await SharedPreferences.getInstance();
    checkAccount();
    if (!await prefs.setString(_key, jsonEncode(prayers))) {
      throw StateError('Dua listesi kaydedilemedi.');
    }
  }
  Future<void> clear() async {
    checkAccount();
    final prefs = await SharedPreferences.getInstance();
    checkAccount();
    await prefs.remove(_key);
  }
}
