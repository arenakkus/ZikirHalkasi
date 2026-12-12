// Partial deletion adapter. Requires verified access revocation.
// Completed task documents retain only non-identifying completion fields.
// Full anonymization also requires intention, participant, membership and audit cleanup.
export async function cleanHatimTasks(db,{uid,groupId,intentionId},{enabled=false,revoked=false}={}){
 const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
 if(!enabled||revoked!==true||![uid,groupId,intentionId].every(valid))throw Error('Blocked');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const intention=group.collection('intentions').doc(intentionId);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group),i=await tx.get(intention);
 if(!g.exists||g.data().schemaVersion!==2||g.data().kind!=='hatim'||!i.exists)throw Error('Invalid group');
 const tasks=await tx.get(intention.collection('cuz').where('uid','==',uid).limit(31));
 if(tasks.size>30)throw Error('Invalid task count');
 for(const task of tasks.docs){
 const d=task.data();
 if(!Number.isInteger(d.cuz)||d.cuz<1||d.cuz>30||task.id!==String(d.cuz)||typeof d.done!=='boolean')throw Error('Invalid task');
 if(d.done)tx.set(task.ref,{cuz:d.cuz,done:true});
 else{
 if(i.data().prayerRecorded===true)throw Error('Closed intention has unfinished task');
 tx.delete(task.ref);
 }
 }
 if(!tasks.empty)tx.update(group,{closingCountersVerified:false});
 return {processed:tasks.size,completedPreserved:tasks.docs.filter(t=>t.data().done).length};
 });
}
// Must enumerate all affected intentions and verify no remaining uid references.
// Not a complete deletion adapter; no deployment or live execution.
