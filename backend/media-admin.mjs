// Trusted backend only; actor must be a verified Firebase token.
export async function saveMediaSettings(db, actor, settings, serverTimestamp) {
 if (!actor?.uid || actor.admin !== true || actor.email_verified !== true) throw Error('Forbidden');
 const limits={photoMaxBytes:[1024,512000],videoMaxBytes:[1024,2097152],videoMaxSeconds:[1,30],dailyLimit:[0,20]};
 const clean={};
 for(const k of ['photosEnabled','videosEnabled','downloadsEnabled']){
  if(typeof settings[k]!=='boolean')throw Error('Invalid settings');
  clean[k]=settings[k];
 }
 for(const [k,[min,max]] of Object.entries(limits)){
  if(!Number.isInteger(settings[k])||settings[k]<min||settings[k]>max)throw Error('Invalid limit');
  clean[k]=settings[k];
 }
 const ref=db.collection('settings').doc('media');
 const audit=db.collection('adminAudit').doc();
 await db.runTransaction(async tx=>{
  const previous=await tx.get(ref);
  tx.set(ref,{...clean,updatedAt:serverTimestamp()});
  tx.set(audit,{actorUid:actor.uid,action:'media.settings.update',before:previous.data()??null,after:clean,createdAt:serverTimestamp()});
 });
}
