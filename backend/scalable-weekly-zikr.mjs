import {assertNoOverdueTasks,writePersonalTask} from './scalable-personal-ledger.mjs';
// V2 contribution ledger; allocation and weekly closing are separate operations.
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function completeScalableZikr(db,{groupId,uid,taskId,operationId,amount},now=Date.now()){
 if(![groupId,uid,taskId,operationId].every(valid)||!Number.isSafeInteger(amount)||amount<1)throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const task=group.collection('zikrTasks').doc(taskId);
 const entry=task.collection('contributions').doc(operationId);
 return db.runTransaction(async tx=>{
 const [g,t,e]=await Promise.all([tx.get(group),tx.get(task),tx.get(entry)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().kind!=='zikr'||!t.exists||t.data().uid!==uid)throw Error('Forbidden');
 if(e.exists){
 if(e.data().amount!==amount)throw Error('Operation conflict');
 return {completed:true};
 }
 const data=t.data();
 if(!Number.isSafeInteger(data.done)||!Number.isSafeInteger(data.amount)||data.done<0||amount>data.amount-data.done)throw Error('Invalid completion');
 writePersonalTask(tx,db,{uid,groupId,kind:'zikr',taskId,deadline:data.deadline,done:data.done+amount,target:data.amount});
 tx.update(group,{closingCountersVerified:false});
 tx.update(task,{done:data.done+amount});
 tx.create(entry,{amount,uid,createdAt:now,allocated:false});
 return {completed:true};
 });
}

export async function claimScalableZikr(db,{groupId,uid,weekId,taskId,amount},now=Date.now()){
 if(![groupId,uid,weekId,taskId].every(valid)||!Number.isSafeInteger(amount)||amount<1||amount>1000000)throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const week=group.collection('weeks').doc(weekId);
 const task=group.collection('zikrTasks').doc(taskId);
 return db.runTransaction(async tx=>{
 const [g,m,w,p,t]=await Promise.all([tx.get(group),tx.get(group.collection('members').doc(uid)),tx.get(week),tx.get(week.collection('participants').doc(uid)),tx.get(task)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().kind!=='zikr'||g.data().currentWeekId!==weekId||!m.exists||m.data().active!==true||!w.exists||now<w.data().startsAt||now>=w.data().endsAt||!p.exists||p.data().response!=='accepted')throw Error('Unavailable');
 if(t.exists){
 const old=t.data();
 if(old.uid!==uid||old.weekId!==weekId||old.amount!==amount)throw Error('Operation conflict');
 return {claimed:true};
 }
 await assertNoOverdueTasks(tx,db,uid,now);
 writePersonalTask(tx,db,{uid,groupId,kind:'zikr',taskId,deadline:w.data().endsAt,done:0,target:amount});
 tx.create(task,{uid,weekId,amount,done:0,deadline:w.data().endsAt});
 return {claimed:true};
 });
}
