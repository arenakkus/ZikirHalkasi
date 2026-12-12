// V2 contribution ledger; allocation and weekly closing are separate operations.
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function completeScalableZikr(db,{groupId,uid,taskId,operationId,amount},now=Date.now()){
 if(![groupId,uid,taskId,operationId].every(valid)||!Number.isSafeInteger(amount)||amount<1)throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const task=group.collection('zikrTasks').doc(taskId);
 const entry=task.collection('contributions').doc(operationId);
 return db.runTransaction(async tx=>{
 const [g,t,e]=await Promise.all([tx.get(group),tx.get(task),tx.get(entry)]);
 if(!g.exists||g.data().kind!=='zikr'||!t.exists||t.data().uid!==uid)throw Error('Forbidden');
 if(e.exists){
 if(e.data().amount!==amount)throw Error('Operation conflict');
 return {completed:true};
 }
 const data=t.data();
 if(!Number.isSafeInteger(data.done)||!Number.isSafeInteger(data.amount)||data.done<0||amount>data.amount-data.done)throw Error('Invalid completion');
 tx.update(task,{done:data.done+amount});
 tx.create(entry,{amount,uid,createdAt:now,allocated:false});
 return {completed:true};
 });
}
