import {validateMedia} from './media-policy.mjs';

// Trusted backend only. Caller must authenticate uid and inspect actual media.
// Reserve before publication; failed reservations may consume quota conservatively.
export async function reserveMedia(db, uid, inspected) {
  if (typeof uid !== 'string' || !uid || uid.includes('/')) throw new Error('Invalid account');
  const day = new Date().toISOString().slice(0,10);
  const settings = db.collection('settings').doc('media');
  const quota = db.collection('mediaQuota').doc(uid).collection('days').doc(day);
  return db.runTransaction(async tx => {
    const config = await tx.get(settings);
    const previous = await tx.get(quota);
    const count = previous.exists ? previous.data().count : 0;
    if (!validateMedia(config.data(), inspected, count)) return false;
    tx.set(quota, {count:count+1, day});
    return true;
  });
}
