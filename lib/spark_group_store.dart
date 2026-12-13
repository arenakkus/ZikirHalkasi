import 'spark_task_ledger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Emulator prototype only; requires matching tested security rules.
class SparkGroupStore {
  static const enabled = bool.fromEnvironment('ENABLE_SPARK_GROUPS');
  final FirebaseFirestore db;
  SparkGroupStore(this.db);
  String get uid {
    final user = FirebaseAuth.instance.currentUser;
    if (!enabled || user == null || !user.emailVerified) {
      throw StateError('Halka bağlantısı kullanılamıyor.');
    }
    return user.uid;
  }
  CollectionReference<Map<String,dynamic>> get groups =>
      db.collection('sparkGroups');
  Future<String> createPublicHatim(String name) async {
    final owner = uid;
    final title = name.trim();
    if (title.isEmpty || title.length > 80) throw ArgumentError('Halka adı');
    final group = groups.doc();
    final batch = db.batch();
    batch.set(group, {'name':title,'kind':'hatim','owner':owner,'private':false,'createdAt':FieldValue.serverTimestamp()});
    batch.set(group.collection('members').doc(owner), {'active':true});
    batch.set(db.collection('sparkDirectory').doc(group.id), {'name':title,'kind':'hatim'});
    await batch.commit();
    return group.id;
  }
  Stream<QuerySnapshot<Map<String,dynamic>>> directory() {
    uid;
    return db.collection('sparkDirectory').limit(30).snapshots();
  }
  Future<void> joinPublic(String id) async {
    final member = uid;
    final group = groups.doc(id);
    await db.runTransaction((tx) async {
      final g = await tx.get(group);
      final ref = group.collection('members').doc(member);
      final m = await tx.get(ref);
      if (!g.exists || g.data()?['private'] != false) throw StateError('Halka kapalı.');
      if (!m.exists) tx.set(ref, {'active':true});
    });
  }

  // Week and intention documents must be provisioned by a trusted process.
  Future<void> acceptWeek(String id, String weekId) async {
    final member = uid;
    final group = groups.doc(id);
    await db.runTransaction((tx) async {
      final g = await tx.get(group);
      final m = await tx.get(group.collection('members').doc(member));
      final week = group.collection('weeks').doc(weekId);
      final w = await tx.get(week);
      if (!g.exists || g.data()?['currentWeekId'] != weekId ||
          m.data()?['active'] != true || !w.exists) {
        throw StateError('Aktif halka üyeliği gerekli.');
      }
      tx.set(week.collection('participants').doc(member), {'accepted':true});
    });
  }

  Future<void> claimCuz(String id, String weekId, String intentionId, int cuz) async {
    final member = uid;
    if (cuz < 1 || cuz > 30) throw ArgumentError('Cüz numarası');
    final group = groups.doc(id);
    final week = group.collection('weeks').doc(weekId);
    final intention = group.collection('intentions').doc(intentionId);
    final task = intention.collection('cuz').doc(cuz.toString());
    await db.runTransaction((tx) async {
      final g = await tx.get(group);
      final m = await tx.get(group.collection('members').doc(member));
      final w = await tx.get(week);
      final p = await tx.get(week.collection('participants').doc(member));
      final i = await tx.get(intention);
      final t = await tx.get(task);
      final ledger = SparkTaskLedger(db).task(member,id,intentionId,cuz);
      final existing = await tx.get(ledger);
      if (existing.exists || w.data()?['endsAt'] is! Timestamp) throw StateError('Görev kaydı geçersiz.');
      if (g.data()?['currentWeekId'] != weekId || m.data()?['active'] != true ||
          !w.exists || p.data()?['accepted'] != true ||
          i.data()?['open'] != true || t.exists) {
        throw StateError('Cüz alınamıyor.');
      }
      tx.set(task, {'uid':member,'cuz':cuz,'weekId':weekId,'done':false});
      tx.set(ledger, {'groupId':id,'intentionId':intentionId,'cuz':cuz,'deadline':w.data()!['endsAt'],'done':false});
    });
  }

  // Prototype: completion preserves the original assignment and week.
  // Rules must verify the matching ledger and counter before enabling writes.
  Future<void> completeCuz(String id, String intentionId, int cuz) async {
    final member = uid;
    if (cuz < 1 || cuz > 30) throw ArgumentError('Cüz numarası');
    final group = groups.doc(id);
    final intention = group.collection('intentions').doc(intentionId);
    final task = intention.collection('cuz').doc(cuz.toString());
    await db.runTransaction((tx) async {
      final i = await tx.get(intention);
      final t = await tx.get(task);
      final ledger = SparkTaskLedger(db).task(member,id,intentionId,cuz);
      final entry = await tx.get(ledger);
      if (!entry.exists || entry.data()?['done'] != t.data()?['done']) throw StateError('Görev kaydı uyuşmuyor.');
      if (!t.exists || t.data()?['uid'] != member) {
        throw StateError('Bu cüz size ait değil.');
      }
      if (t.data()?['done'] == true) return;
      final completed = i.data()?['completedCount'];
      if (i.data()?['open'] != true || completed is! int ||
          completed < 0 || completed >= 30) {
        throw StateError('Hatim durumu geçersiz.');
      }
      tx.update(task, {'done':true,'completedAt':FieldValue.serverTimestamp()});
      tx.update(intention, {'completedCount':completed+1});
      tx.update(ledger, {'done':true});
    });
  }
}
