import {weeklyPhase} from './scalable-weekly-clock.mjs';
import {createHash} from 'node:crypto';
export async function prepareScalableReminder(db,{groupId,uid,weekId},{enabled=false,now=Date.now()}={}){
 if(!enabled||![groupId,uid,weekId].every(x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x)))throw Error('Unavailable');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const key=createHash('sha256').update(JSON.stringify([groupId,weekId,uid])).digest('hex');
 const notice=group.collection('outbox').doc(key);
 return db.runTransaction(async tx=>{
 const [g,w,m,n]=await Promise.all([tx.get(group),tx.get(group.collection('weeks').doc(weekId)),tx.get(group.collection('members').doc(uid)),tx.get(notice)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().currentWeekId!==weekId||!w.exists||weeklyPhase(w.data(),now)!=='review'||!m.exists||m.data().active!==true)return {queued:false};
 if(n.exists)return {queued:false};
 const tasks=await tx.get(db.collection('weeklyPersonalTasksV2').doc(uid).collection('tasks').where('groupId','==',groupId).where('deadline','==',w.data().endsAt).where('finished','==',false).limit(1));
 if(tasks.empty)return {queued:false};
 tx.create(notice,{uid,weekId,type:'fridayReminder',status:'pending',expiresAt:w.data().endsAt,title:'Zikir Halkası',body:'Uygulamada yeni bir güncelleme var.'});
 return {queued:true};
 });
}
