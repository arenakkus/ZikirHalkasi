import {needsReminder} from './scalable-weekly-clock.mjs';
export async function enqueueFridayReminders(db,groupId,now=Date.now()){
 if(typeof groupId!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(groupId))throw Error('Invalid group');
 const ref=db.collection('weeklyCycles').doc(groupId);
 return db.runTransaction(async tx=>{
 const snap=await tx.get(ref);
 if(!snap.exists)return 0;
 const state=snap.data();
 const ids=[...new Set(state.tasks.filter(t=>needsReminder(t,state.week,now)).map(t=>t.uid))];
 // Bound writes; subsequent scheduler passes can enqueue the remaining recipients.
 const entries=ids.map(uid=>({uid,ref:ref.collection('outbox').doc(Buffer.from(JSON.stringify(['friday',state.week.startsAt,uid])).toString('base64url'))}));
 const existing=await Promise.all(entries.map(e=>tx.get(e.ref)));
 const pending=entries.filter((_,i)=>!existing[i].exists).slice(0,200);
 for(const e of pending)tx.create(e.ref,{uid:e.uid,type:'fridayReminder',weekStart:state.week.startsAt,expiresAt:state.week.endsAt,status:'pending',title:'Haftalık hatırlatma',body:'Uygulamada görevlerinizi kontrol edebilirsiniz.'});
 return pending.length;
 });
}
