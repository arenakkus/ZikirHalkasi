// Turkey time UTC+03:00; common weekly window, not per-member duration.
const DAY=86400000;
export function weeklySchedule(start){
 if(!Number.isSafeInteger(start))throw Error('Invalid start');
 const local=new Date(start+3*3600000);
 if(local.getUTCDay()!==1||local.getUTCHours()!==0||local.getUTCMinutes()!==0||local.getUTCSeconds()!==0||local.getUTCMilliseconds()!==0)throw Error('Monday midnight required');
 return {startsAt:start,reminderAt:start+6*DAY,endsAt:start+7*DAY};
}
export function lateJoinAllowed(schedule,now){return now>=schedule.startsAt&&now<schedule.endsAt;}
export function reminderDue(schedule,now){return now>=schedule.reminderAt&&now<schedule.endsAt;}
