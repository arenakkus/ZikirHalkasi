// Pure prototype: a target is informational, not a prayer eligibility threshold.
export function zikrSummary(tasks,groupId,weekStart,beneficiaryId){
 const relevant=tasks.filter(t=>t.kind==='zikr'&&t.groupId===groupId&&t.weekStart===weekStart&&t.beneficiaryId===beneficiaryId);
 return {pledged:relevant.reduce((n,t)=>n+t.amount,0),completed:relevant.reduce((n,t)=>n+t.done,0)};
}
export function zikrPrayerEligible(summary){
 return Number.isSafeInteger(summary.completed)&&summary.completed>0;
}
export function recordZikrPrayer(summary,previous=0){
 if(!Number.isSafeInteger(previous)||previous<0||!zikrPrayerEligible(summary)||summary.completed<=previous)throw Error('No new completed zikr');
 return {recordedTotal:summary.completed,newAmount:summary.completed-previous};
}
