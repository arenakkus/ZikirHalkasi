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
 return {groups:p.docs.map(d=>{const g=d.data();return {id:d.id,name:g.name,kind:g.kind,target:g.target,memberCount:g.memberCount};}),next:p.next};
}
export async function scalableMyTasks(db,uid,after=null){
 if(!valid(uid))throw Error('Forbidden');
 const p=await page(db.collection('weeklyPersonalTasksV2').doc(uid).collection('tasks'),after);
 return {tasks:p.docs.map(d=>{const t=d.data();return {groupId:t.groupId,taskId:t.taskId,kind:t.kind,deadline:t.deadline,done:t.done,target:t.target};}),next:p.next};
}
