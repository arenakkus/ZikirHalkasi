const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
function guard(ids,enabled,revoked){
 if(!enabled||revoked!==true||!ids.every(valid))throw Error('Blocked');
}
// Preserve queue order and progress. This removes direct identifiers,
// not necessarily every indirect identifier or historical linkage.
export function stripIntentionIdentity(data,uid){
 const result={...data};
 if(result.uid===uid)delete result.uid;
 if(result.prayerRecordedBy===uid)delete result.prayerRecordedBy;
 return result;
}
export async function cleanIntentionIdentity(db,{uid,groupId},{enabled=false,revoked=false}={}){
 guard([uid,groupId],enabled,revoked);
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().schemaVersion!==2)throw Error('Invalid group');
 const [beneficiaries,actors]=await Promise.all([
 tx.get(group.collection('intentions').where('uid','==',uid).limit(100)),
 tx.get(group.collection('intentions').where('prayerRecordedBy','==',uid).limit(100))
 ]);
 const unique=new Map([...beneficiaries.docs,...actors.docs].map(d=>[d.id,d]));
 for(const d of unique.values())tx.set(d.ref,stripIntentionIdentity(d.data(),uid));
 return {verified:unique.size===0,processed:unique.size};
 });
}
export async function cleanWeekParticipant(db,{uid,groupId,weekId},{enabled=false,revoked=false}={}){
 guard([uid,groupId,weekId],enabled,revoked);
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const participant=group.collection('weeks').doc(weekId).collection('participants').doc(uid);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().schemaVersion!==2)throw Error('Invalid group');
 tx.delete(participant);
 return {verified:true};
 });
}
// Caller must enumerate every historical week and affected group, including
// groups where the user was a former owner. No production activation.
