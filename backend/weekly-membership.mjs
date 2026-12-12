import {addLateMember} from './weekly-participation.mjs';
import {addBeneficiary} from './weekly-hatim-cycle.mjs';
export function approveWeeklyMember(state,actor,uid,now){
 if(actor!==state.owner||typeof uid!=='string'||!uid)throw Error('Forbidden');
 if(state.memberIds.includes(uid))return state;
 if(state.memberIds.length>=20)throw Error('Group capacity');
 const week=addLateMember(state.week,uid,now,true);
 return {...state,week,memberIds:[...state.memberIds,uid],
 hatims:state.kind==='hatim'?addBeneficiary(state.hatims,uid):state.hatims,
 zikrSlots:state.kind==='zikr'?[...state.zikrSlots,{id:uid,target:state.target,total:0,prayerRecorded:false}]:state.zikrSlots};
}
export async function decideWeeklyMembership(db,groupId,actor,uid,approve,now=Date.now()){
 if(![groupId,actor,uid].every(x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x))||typeof approve!=='boolean')throw Error('Invalid request');
 const group=db.collection('weeklyCycles').doc(groupId);
 const request=group.collection('requests').doc(uid);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group),r=await tx.get(request);
 if(!g.exists||g.data().owner!==actor||!r.exists||r.data().uid!==uid)throw Error('Forbidden');
 if(approve)tx.set(group,approveWeeklyMember(g.data(),actor,uid,now));
 tx.delete(request);
 return {approved:approve};
 });
}
