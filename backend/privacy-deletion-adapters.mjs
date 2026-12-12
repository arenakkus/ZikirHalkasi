// Only run after verified write revocation and shared record reconciliation.
function guard(uid,enabled,revoked){
 if(!enabled||revoked!==true||typeof uid!=='string'||!uid||uid.includes('/'))throw Error('Deletion blocked');
}
export async function removeProfile(db,uid,{enabled=false,revoked=false}={}){
 guard(uid,enabled,revoked);
 const ref=db.collection('profiles').doc(uid);
 await ref.delete();
 return {verified:!(await ref.get()).exists};
}
export async function removeV2PersonalTasks(db,uid,{enabled=false,revoked=false,sharedReconciled=false}={}){
 guard(uid,enabled,revoked);
 if(!sharedReconciled)throw Error('Shared records not reconciled');
 const ref=db.collection('weeklyPersonalTasksV2').doc(uid);
 await db.recursiveDelete(ref);
 const remaining=await ref.collection('tasks').limit(1).get();
 return {verified:remaining.empty&&!(await ref.get()).exists};
}
export async function removeNotificationBindings(db,uid,{enabled=false,revoked=false}={}){
 guard(uid,enabled,revoked);
 const devices=db.collection('weeklyNotificationDevices').doc(uid).collection('devices');
 const bindings=db.collection('weeklyDeviceBindings');
 for(const query of [devices,bindings.where('uid','==',uid)]){
 const page=await query.limit(100).get();
 for(const doc of page.docs){
 await db.runTransaction(async tx=>{
 const binding=bindings.doc(doc.id),device=devices.doc(doc.id);
 const current=await tx.get(binding);
 if(current.exists&&current.data().uid===uid)tx.delete(binding);
 tx.delete(device);
 });
 }
 }
 const [d,b]=await Promise.all([devices.limit(1).get(),bindings.where('uid','==',uid).limit(1).get()]);
 return {verified:d.empty&&b.empty};
}
// Partial adapters only: legacy tasks, media, shared data, legal retention,
// auth deletion and device-local data still require independent handling.
