import 'dart:convert';
import 'dart:math';
import 'weekly_api.dart';

class WeeklyActions {
  WeeklyActions(this.groupId, this.refresh);
  final String groupId;
  final Future<void> Function() refresh;
  final _api = WeeklyApi();
  final _pending = <String, String>{};
  String _id() {
    final random = Random.secure();
    return List.generate(24, (_) => random.nextInt(256)
        .toRadixString(16).padLeft(2, '0')).join();
  }
  Future<void> _send(Map<String, dynamic> command) async {
    final key = jsonEncode(command);
    final id = _pending.putIfAbsent(key, _id);
    await _api.submit(groupId, id, command);
    _pending.remove(key);
    // A failed refresh must not turn a committed contribution into a retry.
    try { await refresh(); } catch (_) {}
  }
  Future<void> respondV2(String weekId, bool accept) =>
      _send({'type':'respond','weekId':weekId,'accept':accept});
  Future<void> claimCuzV2(String weekId, String intentionId, int cuz) =>
      _send({'type':'claimCuz','weekId':weekId,'intentionId':intentionId,'cuz':cuz});
  Future<void> completeCuzV2(String intentionId, int cuz) =>
      _send({'type':'completeCuz','intentionId':intentionId,'cuz':cuz});
  Future<void> claimZikrV2(String weekId, int amount) async {
    final key = 'v2:$weekId:$amount';
    final id = _pending.putIfAbsent(key, _id);
    await _send({'type':'claimZikr','weekId':weekId,'taskId':id,'amount':amount});
    _pending.remove(key);
  }
  Future<void> completeZikrV2(String taskId, int amount) =>
      _send({'type':'completeZikr','taskId':taskId,'amount':amount});
  Future<void> prayerV2(String intentionId) =>
      _send({'type':'prayer','intentionId':intentionId});
  Future<void> respond(bool accept) =>
      _send({'type': 'respond', 'accept': accept});
  Future<void> claimCuz(String hatimId, int cuz) =>
      _send({'type': 'claim', 'task': {
        'id': 'cuz_${hatimId}_$cuz', 'kind': 'hatim',
        'hatimId': hatimId, 'cuz': cuz, 'amount': 1}});
  Future<void> claimZikr(int amount) async {
    final key = 'claimZikr:$amount';
    final id = _pending.putIfAbsent(key, _id);
    await _send({'type': 'claim', 'task': {
      'id': id, 'kind': 'zikr', 'amount': amount}});
    _pending.remove(key);
  }
  Future<void> complete(String id, int amount) =>
      _send({'type': 'complete', 'id': id, 'amount': amount});
  Future<void> assignCuz(String uid, String hatimId, int cuz) =>
      _send({'type':'claim','exception':true,'task':{
        'uid':uid,'id':'cuz_${hatimId}_$cuz','kind':'hatim',
        'hatimId':hatimId,'cuz':cuz,'amount':1}});
  Future<void> prayer(String id) =>
      _send({'type': 'prayer', 'id': id});
  Future<void> zikrPrayer(String id) =>
      _send({'type': 'zikrPrayer', 'id': id});
}
