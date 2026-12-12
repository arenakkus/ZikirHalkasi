import {createHash} from 'node:crypto';
export function personalTaskRef(db,uid,groupId,kind,taskId){
 const key=createHash('sha256').update(JSON.stringify([groupId,kind,taskId])).digest('hex');
 return db.collection('weeklyPersonalTasksV2').doc(uid).collection('tasks').doc(key);
}
export async function assertNoOverdueTasks(tx,db,uid,now){
 const query=db.collection('weeklyPersonalTasksV2').doc(uid).collection('tasks').where('finished','==',false).where('deadline','<=',now).limit(1);
 const result=await tx.get(query);
 if(!result.empty)throw Error('Outstanding tasks');
}
export function writePersonalTask(tx,db,{uid,groupId,kind,taskId,deadline,done,target}){
 if(!Number.isSafeInteger(done)||!Number.isSafeInteger(target)||done<0||target<1||done>target||!Number.isSafeInteger(deadline))throw Error('Invalid task');
 tx.set(personalTaskRef(db,uid,groupId,kind,taskId),{groupId,kind,taskId,deadline,done,target,finished:done===target});
}
