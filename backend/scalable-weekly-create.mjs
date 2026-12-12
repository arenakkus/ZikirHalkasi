import {weeklyClock} from './scalable-weekly-clock.mjs';
export function initialScalableGroup(owner,input,now){
 if(typeof owner!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(owner)||typeof input?.name!=='string'||!input.name.trim()||input.name.trim().length>80||!['hatim','zikr'].includes(input.kind))throw Error('Invalid group');
 const target=input.kind==='hatim'?30:input.target;
 if(!Number.isSafeInteger(target)||target<1||target>1000000)throw Error('Invalid target');
 const week=weeklyClock(now),weekId=String(week.startsAt);
 return {group:{schemaVersion:2,owner,name:input.name.trim(),kind:input.kind,target,private:input.isPrivate!==false,memberCount:1,nextOrder:2,currentWeekId:weekId},week,weekId,member:{uid:owner,order:1,joinedAt:now,active:true},intention:{uid:owner,order:1,target,total:0,completedCount:0,prayerRecorded:false}};
}
export async function createScalableGroup(db,owner,input,now=Date.now()){
 const data=initialScalableGroup(owner,input,now);
 const ref=db.collection('weeklyGroupsV2').doc();
 const week=ref.collection('weeks').doc(data.weekId);
 await db.runTransaction(async tx=>{
 tx.create(ref,data.group);
 tx.create(ref.collection('members').doc(owner),data.member);
 tx.create(ref.collection('intentions').doc('1'),data.intention);
 tx.create(week,data.week);
 tx.create(week.collection('participants').doc(owner),{response:'pending'});
 });
 return {groupId:ref.id};
}
