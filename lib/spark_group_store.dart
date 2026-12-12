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
}
