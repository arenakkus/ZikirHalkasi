const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
async function page(query,after){
 if(after!=null&&!valid(after))throw Error('Invalid cursor');
 query=query.orderBy('__name__');
 if(after!=null)query=query.startAfter(after);
 const result=await query.limit(30).get();
 return {docs:result.docs,next:result.size===30?result.docs[29].id:null};
}
export async function scalableDirectory(db,after=null){
 const p=await page(db.collection('weeklyGroupsV2').where('private','==',false),after);
 return {groups:p.docs.filter(d=>d.data().lifecycle!=='archived').map(d=>{const g=d.data();return {id:d.id,name:g.name,kind:g.kind,target:g.target,memberCount:g.memberCount};}),next:p.next};
}
export async function scalableMyTasks(db,uid,after=null){
 if(!valid(uid))throw Error('Forbidden');
 const p=await page(db.collection('weeklyPersonalTasksV2').doc(uid).collection('tasks'),after);
 return {tasks:p.docs.map(d=>{const t=d.data();return {groupId:t.groupId,taskId:t.taskId,kind:t.kind,deadline:t.deadline,done:t.done,target:t.target};}),next:p.next};
}

export async function scalableMyGroups(db,uid,after=null){
 if(!valid(uid))throw Error('Forbidden');
 if(after!==null&&!valid(after))throw Error('Invalid cursor');
 let q=db.collectionGroup('members').where('uid','==',uid).where('active','==',true).orderBy('__name__');
 if(after!==null)q=q.startAfter(db.collection('weeklyGroupsV2').doc(after).collection('members').doc(uid));
 const p=await q.limit(30).get();
 const groups=[];
 for(const m of p.docs){
 const ref=m.ref.parent.parent;
 if(ref.parent.id!=='weeklyGroupsV2')continue;
 const g=await ref.get();
 if(g.exists&&g.data().lifecycle!=='archived'&&g.data().schemaVersion===2){const s=g.data();groups.push({id:g.id,name:s.name,kind:s.kind,private:s.private,owner:s.owner===uid,ownerOffer:s.ownerOffer?.to===uid&&s.ownerOffer.from===s.owner&&s.ownerOffer.expiresAt>Date.now()});}
 }
 return {groups,next:p.size===30?p.docs[29].ref.parent.parent.id:null};
}
export async function scalableGroupView(db,groupId,uid,admin=false){
 if(!valid(groupId)||!valid(uid))throw Error('Forbidden');
 const ref=db.collection('weeklyGroupsV2').doc(groupId);
 return db.runTransaction(async tx=>{
 const g=await tx.get(ref),m=await tx.get(ref.collection('members').doc(uid));
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2||!m.exists||m.data().active!==true||(admin&&g.data().owner!==uid))throw Error('Forbidden');
 const s=g.data(),week=ref.collection('weeks').doc(s.currentWeekId);
 const w=await tx.get(week),p=await tx.get(week.collection('participants').doc(uid));
 if(!w.exists)throw Error('Unavailable');
 const result={name:s.name,kind:s.kind,target:s.target,weekId:s.currentWeekId,deadline:w.data().endsAt,response:p.exists?p.data().response:'pending',owner:s.owner===uid};
 const slots=await tx.get(ref.collection('intentions').where('prayerRecorded','==',false).orderBy('order').limit(5));
 result.intentions=[];
 for(const slot of slots.docs){
 const v=slot.data();
 const item={id:slot.id,order:v.order,target:v.target,total:v.total,completedCount:v.completedCount};
 if(s.kind==='hatim'){
 const tasks=await tx.get(slot.ref.collection('cuz').limit(30));
 const claimed=new Set(tasks.docs.map(t=>t.data().cuz));
 item.available=Array.from({length:30},(_,i)=>i+1).filter(n=>!claimed.has(n));
 item.completed=tasks.docs.filter(t=>t.data().done===true).map(t=>t.data().cuz);
 item.mine=tasks.docs.filter(t=>t.data().uid===uid&&t.data().done!==true).map(t=>t.data().cuz);
 }
 if(admin)item.prayerReady=s.kind==='hatim'?v.completedCount===30:result.intentions.length===0&&(v.total>=v.target||(v.total>0&&Date.now()>=w.data().endsAt&&s.closingCountersVerified===true&&s.closingVerifiedWeekId===s.currentWeekId&&s.pendingAllocations===0));
 result.intentions.push(item);
 }
 if(admin){result.memberCount=s.memberCount;result.closingVerified=s.closingCountersVerified===true&&s.closingVerifiedWeekId===s.currentWeekId;}
 return result;
 });
}
