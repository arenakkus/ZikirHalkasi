import {assertNoOverdueTasks,writePersonalTask} from './scalable-personal-ledger.mjs';
// V2 storage building block; not yet exposed by the API.
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function claimScalableCuz(db,{groupId,uid,weekId,intentionId,cuz},now=Date.now(),{actor=uid,exception=false}={}){
 if(![groupId,uid,weekId,intentionId].every(valid)||!Number.isInteger(cuz)||cuz<1||cuz>30)throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const week=group.collection('weeks').doc(weekId);
 const intention=group.collection('intentions').doc(intentionId);
 const task=intention.collection('cuz').doc(String(cuz));
 return db.runTransaction(async tx=>{
 const [g,m,w,p,i,t]=await Promise.all([tx.get(group),tx.get(group.collection('members').doc(uid)),tx.get(week),tx.get(week.collection('participants').doc(uid)),tx.get(intention),tx.get(task)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().kind!=='hatim'||g.data().currentWeekId!==weekId||!m.exists||!m.data().active||!w.exists||now<w.data().startsAt||now>=w.data().endsAt||!p.exists||p.data().response!=='accepted'||!i.exists||i.data().prayerRecorded)throw Error('Unavailable');
 if(actor!==uid&&g.data().owner!==actor)throw Error('Forbidden');
 if(exception&&g.data().owner!==actor)throw Error('Forbidden');
 if(t.exists){if(t.data().uid===uid)return {claimed:true};throw Error('Already claimed');}
 if(!exception)await assertNoOverdueTasks(tx,db,uid,now);
 writePersonalTask(tx,db,{uid,groupId,kind:'hatim',taskId:intentionId+'_'+cuz,deadline:w.data().endsAt,done:0,target:1});
 tx.create(task,{uid,weekId,cuz,deadline:w.data().endsAt,done:false});
 return {claimed:true};
 });
}
export async function completeScalableCuz(db,{groupId,uid,intentionId,cuz}){
 if(![groupId,uid,intentionId].every(valid)||!Number.isInteger(cuz)||cuz<1||cuz>30)throw Error('Invalid request');
 const intention=db.collection('weeklyGroupsV2').doc(groupId).collection('intentions').doc(intentionId);
 const task=intention.collection('cuz').doc(String(cuz));
 return db.runTransaction(async tx=>{
 const [g,i,t]=await Promise.all([tx.get(intention.parent.parent),tx.get(intention),tx.get(task)]);
 if(!g.exists||g.data().lifecycle==='archived'||!i.exists||!t.exists||t.data().uid!==uid)throw Error('Forbidden');
 if(t.data().done)return {completed:true};
 if(i.data().prayerRecorded)throw Error('Closed');
 const count=i.data().completedCount??0;
 if(!Number.isInteger(count)||count<0||count>=30)throw Error('Invalid count');
 writePersonalTask(tx,db,{uid,groupId,kind:'hatim',taskId:intentionId+'_'+cuz,deadline:t.data().deadline,done:1,target:1});
 tx.update(intention.parent.parent,{closingCountersVerified:false});
 tx.update(task,{done:true});
 tx.update(intention,{completedCount:count+1});
 return {completed:true};
 });
}
