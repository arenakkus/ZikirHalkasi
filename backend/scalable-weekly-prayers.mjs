import {weeklyPrayerAmount} from './scalable-zikr-allocation.mjs';
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function recordScalablePrayer(db,{groupId,actor,intentionId},now=Date.now()){
 if(![groupId,actor,intentionId].every(valid)||!Number.isSafeInteger(now))throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const intention=group.collection('intentions').doc(intentionId);
 return db.runTransaction(async tx=>{
 const [g,i]=await Promise.all([tx.get(group),tx.get(intention)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2||g.data().owner!==actor||!i.exists)throw Error('Forbidden');
 const s=g.data(),slot=i.data();
 if(slot.prayerRecorded)return {recorded:true,amount:slot.prayerAmount};
 const w=await tx.get(group.collection('weeks').doc(s.currentWeekId));
 if(!w.exists)throw Error('Missing week');
 let amount=0;
 if(s.kind==='hatim'&&slot.completedCount===30)amount=30;
 if(s.kind==='zikr'){
 const queue=await tx.get(group.collection('intentions').orderBy('order'));
 const first=queue.docs.find(d=>!d.data().prayerRecorded);
 if(!first||first.id!==intentionId)throw Error('Intention order');
 const closing=now>=w.data().endsAt;
 if(closing&&slot.total<slot.target&&(s.closingCountersVerified!==true||s.closingVerifiedWeekId!==s.currentWeekId||s.pendingAllocations!==0))throw Error('Closing verification required');
 amount=weeklyPrayerAmount(slot,closing);
 }
 if(!amount)throw Error('Prayer not ready');
 tx.update(group,{closingCountersVerified:false});
 tx.update(intention,{prayerRecorded:true,prayerAmount:amount,prayerRecordedAt:now,prayerRecordedBy:actor});
 return {recorded:true,amount};
 });
}
