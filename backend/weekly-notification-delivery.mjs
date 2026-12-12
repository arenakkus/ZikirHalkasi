import {needsReminder} from './scalable-weekly-clock.mjs';
// Trusted worker only. Token registration and consent must be implemented before enabling.
export async function deliverWeeklyNotice({db,messaging,groupId,noticeId,eligible,enabled=false}){
 if(!enabled||typeof eligible!=='function')throw Error('Unavailable');
 const group=db.collection('weeklyCycles').doc(groupId);
 const ref=group.collection('outbox').doc(noticeId);
 const claimed=await db.runTransaction(async tx=>{
 const g=await tx.get(group),n=await tx.get(ref);
 if(!g.exists||!n.exists||n.data().status!=='pending')return null;
 const s=g.data(),v=n.data(),now=Date.now();
 if(!s.memberIds.includes(v.uid)||(v.expiresAt&&v.expiresAt<=now)||(v.type==='fridayReminder'&&(v.weekStart!==s.week.startsAt||!s.tasks.some(t=>t.uid===v.uid&&needsReminder(t,s.week,now))))){
 tx.update(ref,{status:'cancelled'});return null;
 }
 tx.update(ref,{status:'sending',attemptedAt:now});return {uid:v.uid};
 });
 if(!claimed)return 'skipped';
 try{
 if(!await eligible(claimed.uid)){await ref.update({status:'cancelled'});return 'cancelled';}
 const devices=await db.collection('weeklyNotificationDevices').doc(claimed.uid).collection('devices').where('enabled','==',true).limit(20).get();
 const tokens=[...new Set(devices.docs.map(d=>d.data().token).filter(t=>typeof t==='string'&&t.length>0))];
 if(!tokens.length){await ref.update({status:'noDevices'});return 'noDevices';}
 const result=await messaging.sendEachForMulticast({tokens,notification:{title:'Zikir Halkası',body:'Uygulamada yeni bir güncelleme var.'}});
 await ref.update({status:result.failureCount?'partialFailure':'sent',successCount:result.successCount,failureCount:result.failureCount});
 return result.failureCount?'partialFailure':'sent';
 }catch{await ref.update({status:'deliveryUnknown'});return 'deliveryUnknown';}
}
