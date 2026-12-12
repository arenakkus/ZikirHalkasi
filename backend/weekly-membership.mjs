import {addLateMember} from './weekly-participation.mjs';
import {addBeneficiary} from './weekly-hatim-cycle.mjs';
export function approveWeeklyMember(state,actor,uid,now){
 if(actor!==state.owner||typeof uid!=='string'||!uid)throw Error('Forbidden');
 if(state.memberIds.includes(uid))return state;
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

export function leaveWeeklyMember(state,uid){
 if(uid===state.owner)throw Error('Transfer ownership first');
 if(!state.memberIds.includes(uid))return state;
 // Keep all intention and task history, including assigned but unfinished cüz.
 return {...state,memberIds:state.memberIds.filter(x=>x!==uid),
 week:{...state.week,members:state.week.members.filter(m=>m.uid!==uid)},
 hatims:state.hatims.map(h=>h.id===uid?{...h,active:false}:h),
 zikrSlots:state.zikrSlots.map(s=>s.id===uid?{...s,active:false}:s)};
}
export async function leaveWeeklyGroup(db,groupId,uid){
 if(![groupId,uid].every(x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x)))throw Error('Invalid request');
 const ref=db.collection('weeklyCycles').doc(groupId);
 return db.runTransaction(async tx=>{
 const g=await tx.get(ref);
 if(!g.exists)throw Error('Unavailable');
 tx.set(ref,leaveWeeklyMember(g.data(),uid));
 return {left:true};
 });
}

export async function transferWeeklyOwner(db,groupId,actor,nextOwner){
 if(![groupId,actor,nextOwner].every(x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x))||actor===nextOwner)throw Error('Invalid request');
 const ref=db.collection('weeklyCycles').doc(groupId);
 return db.runTransaction(async tx=>{
 const snap=await tx.get(ref);
 if(!snap.exists)throw Error('Unavailable');
 const state=snap.data();
 if(state.owner!==actor||!state.memberIds.includes(nextOwner))throw Error('Forbidden');
 tx.update(ref,{owner:nextOwner});
 return {transferred:true};
 });
}
