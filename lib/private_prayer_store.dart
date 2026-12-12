import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PrivatePrayerStore {
  static const _key = 'private_prayers_v1';
  Future<List<Map<String, dynamic>>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  Future<void> save(List<Map<String, dynamic>> prayers) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, jsonEncode(prayers))) {
      throw StateError('Dua listesi kaydedilemedi.');
    }
  }
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
