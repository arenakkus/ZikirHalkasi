const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function respondScalableWeek(db,{groupId,uid,weekId,accept},now=Date.now()){
 if(![groupId,uid,weekId].every(valid)||typeof accept!=='boolean'||!Number.isSafeInteger(now))throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const week=group.collection('weeks').doc(weekId);
 const participant=week.collection('participants').doc(uid);
 return db.runTransaction(async tx=>{
 const [g,m,w]=await Promise.all([tx.get(group),tx.get(group.collection('members').doc(uid)),tx.get(week)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2||g.data().currentWeekId!==weekId||!m.exists||m.data().active!==true||!w.exists||now<w.data().startsAt||now>=w.data().endsAt)throw Error('Unavailable');
 const response=accept?'accepted':'declined';
 tx.set(participant,{response,updatedAt:now},{merge:true});
 return {response};
 });
}
