import 'package:cloud_firestore/cloud_firestore.dart';

/// Prototype only. Ledger writes must be coupled to shared task writes
/// in the same transaction and enforced by tested Firestore rules.
class SparkTaskLedger {
  final FirebaseFirestore db;
  SparkTaskLedger(this.db);

  CollectionReference<Map<String,dynamic>> tasks(String uid) =>
      db.collection('sparkPersonalTasks').doc(uid).collection('tasks');

  DocumentReference<Map<String,dynamic>> task(String uid, String groupId,
      String intentionId, int cuz) {
    if ([uid,groupId,intentionId].any((s)=>s.isEmpty || s.contains('/')) ||
        cuz < 1 || cuz > 30) {
      throw ArgumentError('Geçersiz görev');
    }
    final key = '${groupId.length}_${groupId}_${intentionId.length}_${intentionId}_$cuz';
    return tasks(uid).doc(key);
  }

  Stream<QuerySnapshot<Map<String,dynamic>>> outstanding(String uid) =>
      tasks(uid).where('done',isEqualTo:false).limit(100).snapshots();

  static bool isOverdue(Map<String,dynamic> task, DateTime now) {
    final deadline = task['deadline'];
    return task['done'] == false && deadline is Timestamp &&
        !deadline.toDate().isAfter(now);
  }
}
