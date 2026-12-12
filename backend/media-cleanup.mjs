// Trusted scheduled backend only; not yet deployed.
export async function cleanupExpiredStatuses(db, bucket, now = new Date()) {
  const expired = await db.collection('statusMedia')
    .where('expiresAt', '<=', now).orderBy('expiresAt').limit(100).get();
  let removed = 0, failed = 0;
  for (const doc of expired.docs) {
    const data = doc.data();
    const path = data.storagePath;
    // Only delete objects in the dedicated status namespace.
    if (typeof path !== 'string' || path !== 'statusMedia/' + doc.id) {
      failed++; continue;
    }
    try {
      await bucket.file(path).delete({ignoreNotFound:true});
      await doc.ref.delete();
      removed++;
    } catch (_) { failed++; }
  }
  return {removed, failed};
}
