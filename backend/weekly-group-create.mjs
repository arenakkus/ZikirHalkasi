import {openWeek} from './weekly-participation.mjs';
import {addBeneficiary} from './weekly-hatim-cycle.mjs';

export function initialWeeklyGroup({groupId,owner,name,kind,target,now,isPrivate=true}){
 if(typeof owner!=='string'||!owner||typeof groupId!=='string'||!groupId||typeof name!=='string'||!name.trim()||name.trim().length>80||!['hatim','zikr'].includes(kind)||!Number.isSafeInteger(now))throw Error('Invalid group');
 if(kind==='zikr'&&(!Number.isSafeInteger(target)||target<1||target>1000000))throw Error('Invalid target');
 const local=new Date(now+10800000);
 const start=Date.UTC(local.getUTCFullYear(),local.getUTCMonth(),local.getUTCDate()-local.getUTCDay())-10800000;
 return {groupId,owner,name:name.trim(),kind,target:kind==='hatim'?30:target,private:isPrivate!==false,cycleId:groupId+'_1',memberIds:[owner],week:openWeek(null,[owner],start),tasks:[],hatims:kind==='hatim'?addBeneficiary([],owner):[],zikrSlots:kind==='zikr'?[{id:owner,target,total:0,prayerRecorded:false}]:[],zikrReserve:0};
}
export async function createWeeklyGroup(db,owner,input,now=Date.now()){
 const ref=db.collection('weeklyCycles').doc();
 const state=initialWeeklyGroup({groupId:ref.id,owner,name:input.name,kind:input.kind,target:input.target,isPrivate:input.isPrivate,now});
 await ref.create(state);
 return {groupId:ref.id};
}
