import {calculateClosingCounters} from './scalable-closing-counters.mjs';
export async function reconcileScalableClosing(db,groupId,{enabled=false,now=Date.now()}={}){
 if(!enabled||typeof groupId!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(groupId)||!Number.isSafeInteger(now))throw Error('Unavailable');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2)throw Error('Unavailable');
 const s=g.data();
 const w=await tx.get(group.collection('weeks').doc(s.currentWeekId));
 if(!w.exists)throw Error('Missing week');
 if(now<w.data().endsAt)return {status:'active'};
 const intentions=await tx.get(group.collection('intentions').where('prayerRecorded','==',false).limit(501));
 if(intentions.size>500)return {status:'requiresPagedReconciliation'};
 const contributions=[];
 if(s.kind==='zikr'){
 const tasks=await tx.get(group.collection('zikrTasks').limit(501));
 if(tasks.size>500)return {status:'requiresPagedReconciliation'};
 for(const task of tasks.docs){
 const entries=await tx.get(task.ref.collection('contributions').where('allocated','==',false).limit(501-contributions.length));
 contributions.push(...entries.docs.map(d=>d.data()));
 if(contributions.length>500)return {status:'requiresPagedReconciliation'};
 }
 }
 const counters=calculateClosingCounters({kind:s.kind,intentions:intentions.docs.map(d=>d.data()),contributions},true);
 tx.update(group,{...counters,closingCountersVerified:true,closingVerifiedWeekId:s.currentWeekId});
 return {status:'verified',...counters};
 });
}
