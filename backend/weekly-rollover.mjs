import {closeWeek} from './weekly-task-ledger.mjs';
import {openWeek,invitationNotices} from './weekly-participation.mjs';
import {prayerReady,cycleFinished} from './weekly-hatim-cycle.mjs';
// Pure planning only; persist state and notification outbox in one transaction.
export function planRollover(state,now){
 const week=state.week;
 if(now<week.endsAt)return {status:'notDue',state,notices:[]};
 const tasks=closeWeek(state.tasks,now);
 const hatims=state.hatims??[];
 const slots=state.zikrSlots??[];
 const ready=prayerReady(hatims);
 // Only the first unfinished zikr allocation is eligible for partial closure.
 const current=slots.find(s=>!s.prayerRecorded);
 const zikrReady=current&&current.total>0&&(current.total>=current.target||state.zikrPrayerWeek!==week.startsAt)?[current.id]:[];
 if(ready.length||zikrReady.length)return {status:'awaitingPrayer',state:{...state,tasks},hatimReady:ready,zikrReady,notices:[]};
 const finished=(hatims.length>0||slots.length>0)&&(!hatims.length||cycleFinished(hatims))&&slots.every(s=>s.prayerRecorded);
 if(finished)return {status:'awaitingOwner',state:{...state,tasks},notices:[{uid:state.owner,id:'restart_'+state.cycleId,title:'Döngü tamamlandı',body:'Yeni döngü başlatmak ister misiniz?'}]};
 const next=openWeek(week,state.memberIds,week.endsAt);
 return {status:'renewed',state:{...state,tasks,week:next},notices:invitationNotices(next)};
}
