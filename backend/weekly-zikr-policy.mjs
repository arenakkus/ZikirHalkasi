// Pure prototype: target is informational; prayer totals are cumulative snapshots.
export function zikrSummary(tasks,groupId,weekStart,beneficiaryId){
 const relevant=tasks.filter(t=>t.kind==='zikr'&&t.groupId===groupId&&t.weekStart===weekStart&&t.beneficiaryId===beneficiaryId);
 return {pledged:relevant.reduce((n,t)=>n+t.amount,0),completed:relevant.reduce((n,t)=>n+t.done,0)};
}
export function zikrPrayerEligible(summary){
 return Number.isSafeInteger(summary.completed)&&summary.completed>0;
}
export function recordZikrPrayer(summary,previous=null,{closing=false}={}){
 if(previous?.finalized)throw Error('Week finalized');
 if(!zikrPrayerEligible(summary)||summary.completed<(previous?.recordedTotal??0))throw Error('Invalid total');
 return {recordedTotal:summary.completed,prayerAmount:summary.completed,finalized:closing===true};
}
