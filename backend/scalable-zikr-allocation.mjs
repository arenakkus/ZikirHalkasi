// V2 allocation: select the earliest intention with remaining capacity transactionally.
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function allocateZikr(db,{groupId,taskId,operationId,intentionId}){
 if(![groupId,taskId,operationId,intentionId].every(valid))throw Error('Invalid identifier');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const entry=group.collection('zikrTasks').doc(taskId).collection('contributions').doc(operationId);
 const intention=group.collection('intentions').doc(intentionId);
 return db.runTransaction(async tx=>{
 const [g,e,i]=await Promise.all([tx.get(group),tx.get(entry),tx.get(intention)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().kind!=='zikr'||!e.exists||!i.exists)throw Error('Unavailable');
 const data=e.data(),slot=i.data();
 const remaining=data.remaining??data.amount;
 if(!Number.isSafeInteger(remaining)||remaining<0)throw Error('Invalid contribution');
 if(data.allocated||remaining===0)return {remaining:0,credited:0};
 if(slot.prayerRecorded||!Number.isSafeInteger(slot.target)||slot.target<1)throw Error('Closed or invalid intention');
 const queue=await tx.get(group.collection('intentions').orderBy('order'));
 const first=queue.docs.find(d=>{const s=d.data();return !s.prayerRecorded&&(s.total??0)<s.target;});
 if(!first||first.id!==intentionId)throw Error('Intention order');
 const total=slot.total??0;
 if(!Number.isSafeInteger(total)||total<0||total>slot.target)throw Error('Invalid total');
 const credited=Math.min(remaining,slot.target-total);
 if(credited===0)return {remaining,credited:0};
 tx.update(group,{closingCountersVerified:false});
 tx.update(intention,{total:total+credited});
 tx.update(entry,{remaining:remaining-credited,allocated:remaining===credited});
 return {remaining:remaining-credited,credited};
 });
}
export function weeklyPrayerAmount({total,target,prayerRecorded},weeklyClosing){
 if(!Number.isSafeInteger(total)||!Number.isSafeInteger(target)||target<1||total<0||total>target)throw Error('Invalid total');
 return !prayerRecorded&&total>0&&(total===target||weeklyClosing===true)?total:0;
}
