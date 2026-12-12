import {creditZikr,closeZikrSlot} from './zikr-carryover.mjs';
import {assignTask,completeTask,closeWeek} from './weekly-task-ledger.mjs';
import {completeCuz,recordPrayer,cycleFinished} from './weekly-hatim-cycle.mjs';
import {openWeek,respond,acceptedMembers} from './weekly-participation.mjs';
// Prototype reducer: trusted server must supply actor and persist atomically.
export function applyWeekly(state,actor,command,now){
 const owner=actor===state.owner;
 const member=state.week.members.some(m=>m.uid===actor);
 switch(command.type){
 case 'respond':
 return {...state,week:respond(state.week,actor,command.accept,now)};
 case 'claim':{
 const t=command.task;
 if(now<state.week.startsAt||now>=state.week.endsAt)throw Error('Week closed');
 const uid=owner&&command.exception===true?t.uid:actor;
 if(!acceptedMembers(state.week).includes(uid))throw Error('Participation required');
 if(t.kind==='hatim'){
 const h=state.hatims.find(h=>h.id===t.hatimId);
 if(!h||h.completed.includes(t.cuz))throw Error('Unavailable cuz');
 }else if(t.kind==='zikr'){
 if(!state.zikrSlots?.some(s=>!s.prayerRecorded))throw Error('No active zikr');
 }else throw Error('Invalid kind');
 return {...state,tasks:assignTask(closeWeek(state.tasks,now),{id:t.id,kind:t.kind,amount:t.amount,...(t.kind==='hatim'?{hatimId:t.hatimId,cuz:t.cuz}:{}),uid,groupId:state.groupId,deadline:state.week.endsAt},{member:true,managerAssigned:owner&&command.exception===true})};
 }
 case 'complete':{
 const t=state.tasks.find(t=>t.id===command.id&&t.uid===actor&&t.groupId===state.groupId);
 if(!t)throw Error('Invalid task');
 if(t.kind==='zikr'){
 const tasks=completeTask(state.tasks,t.id,actor,command.amount);
 const result=creditZikr(state.zikrSlots,command.amount);
 return {...state,tasks,zikrSlots:result.slots,zikrReserve:(state.zikrReserve??0)+result.unallocated};
 }
 const tasks=completeTask(state.tasks,t.id,actor,1);
 return {...state,tasks,hatims:completeCuz(state.hatims,t.hatimId,t.cuz)};
 }
 case 'zikrPrayer':{
 if(!owner)throw Error('Forbidden');
 const current=state.zikrSlots.find(s=>!s.prayerRecorded);
 if(!current||current.id!==command.id)throw Error('Intention order');
 const weeklyClosing=now>=state.week.endsAt&&state.zikrPrayerWeek!==state.week.startsAt;
 return {...state,zikrPrayerWeek:state.week.startsAt,zikrSlots:closeZikrSlot(state.zikrSlots,command.id,{weeklyClosing})};
 }
 case 'prayer':
 if(!owner)throw Error('Forbidden');
 return {...state,hatims:recordPrayer(state.hatims,command.id)};
 case 'renew':
 if(!owner||now<state.week.endsAt||cycleFinished(state.hatims))throw Error('Forbidden');
 return {...state,tasks:closeWeek(state.tasks,now),week:openWeek(state.week,state.memberIds,state.week.endsAt)};
 default:throw Error('Invalid command');
 }
}
