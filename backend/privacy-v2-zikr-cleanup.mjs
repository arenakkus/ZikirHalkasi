// Partial cleanup only: document identifiers and external references still need review.
export async function cleanZikrTask(db,{uid,groupId,taskId},{enabled=false,revoked=false}={}){
 const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
 if(!enabled||revoked!==true||![uid,groupId,taskId].every(valid))throw Error('Blocked');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const task=group.collection('zikrTasks').doc(taskId);
 return db.runTransaction(async tx=>{
 const [g,t]=await Promise.all([tx.get(group),tx.get(task)]);
 if(!g.exists||g.data().schemaVersion!==2||g.data().kind!=='zikr'||!t.exists)throw Error('Invalid task');
 const d=t.data();
 if(d.uid!==uid)throw Error('Wrong owner');
 if(!Number.isSafeInteger(d.done)||!Number.isSafeInteger(d.amount)||d.done<0||d.done>d.amount)throw Error('Invalid amount');
 const entries=await tx.get(task.collection('contributions').where('uid','==',uid).limit(100));
 for(const entry of entries.docs){
 const e=entry.data(),remaining=e.remaining??e.amount;
 if(!Number.isSafeInteger(e.amount)||e.amount<1||!Number.isSafeInteger(remaining)||remaining<0||remaining>e.amount||typeof e.allocated!=='boolean'||(e.allocated&&remaining!==0))throw Error('Invalid contribution');
 tx.set(entry.ref,{amount:e.amount,remaining,allocated:e.allocated});
 }
 if(entries.size>0){
 tx.update(group,{closingCountersVerified:false});
 return {verified:false,processed:entries.size};
 }
 // Keep task parent for allocation worker; no new contribution can use removed uid.
 tx.set(task,{amount:d.done,done:d.done,closed:true});
 tx.update(group,{closingCountersVerified:false});
 return {verified:true,completedPreserved:d.done,unfulfilled:d.amount-d.done};
 });
}
// A retry after final commit must be resolved by the orchestrator using a durable receipt.
// Full deletion requires checking identifiers, other collections and pending allocations.
