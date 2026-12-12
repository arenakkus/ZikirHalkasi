import {planScalableRenewal} from './scalable-weekly-renewal.mjs';
export async function rolloverScalableWeek(db,groupId,{enabled=false,now=Date.now()}={}){
 if(!enabled||typeof groupId!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(groupId)||!Number.isSafeInteger(now))throw Error('Unavailable');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2)throw Error('Unavailable');
 const s=g.data(),weekRef=group.collection('weeks').doc(s.currentWeekId);
 const w=await tx.get(weekRef);
 if(!w.exists)throw Error('Missing week');
 if(now<w.data().endsAt)return {status:'active'};
 // Counters must be maintained by every task, allocation and prayer transaction before activation.
 if(s.closingCountersVerified!==true||s.closingVerifiedWeekId!==s.currentWeekId)return {status:'awaitingVerifiedCounters'};
 const plan=planScalableRenewal({week:w.data(),openIntentions:s.openIntentions,readyPrayers:s.readyPrayers,pendingAllocations:s.pendingAllocations},now);
 if(plan.status!=='renew')return plan;
 const nextId=String(plan.week.startsAt);
 const nextRef=group.collection('weeks').doc(nextId);
 const existing=await tx.get(nextRef);
 if(existing.exists)throw Error('Week conflict');
 tx.create(nextRef,plan.week);
 tx.update(weekRef,{closed:true,closedAt:now});
 tx.update(group,{currentWeekId:nextId,closingCountersVerified:false,closingVerifiedWeekId:null});
 return {status:'renewed',weekId:nextId};
 });
}
