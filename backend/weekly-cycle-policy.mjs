// Pure prototype policy. No personal reasons for unfinished tasks are collected.
const DAY=86400000;
export function sundaySchedule(start){
 if(!Number.isSafeInteger(start))throw Error('Invalid start');
 const d=new Date(start+10800000);
 if(d.getUTCDay()!==0||d.getUTCHours()!==0||d.getUTCMinutes()!==0||d.getUTCSeconds()!==0||d.getUTCMilliseconds()!==0)throw Error('Sunday midnight required');
 return {startsAt:start,reviewAt:start+5*DAY,endsAt:start+7*DAY};
}
export function taskEligibility({member,unfinished,managerAssigned=false}){
 if(!Number.isSafeInteger(unfinished)||unfinished<0)throw Error('Invalid outstanding count');
 return member===true&&(unfinished===0||managerAssigned===true);
}
// Membership is independent of outstanding tasks.
export function mayJoin({approved}){return approved===true;}
export function mayRecordPrayer({completed,alreadyRecorded}){
 return completed===true&&alreadyRecorded!==true;
}
