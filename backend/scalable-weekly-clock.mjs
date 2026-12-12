const DAY=86400000;
const OFFSET=3*3600000;
export function weeklyClock(now){
 if(!Number.isSafeInteger(now))throw Error('Invalid time');
 const local=new Date(now+OFFSET);
 const startsAt=Date.UTC(local.getUTCFullYear(),local.getUTCMonth(),local.getUTCDate()-local.getUTCDay())-OFFSET;
 return {startsAt,reviewAt:startsAt+5*DAY,endsAt:startsAt+7*DAY};
}
export function weeklyPhase(week,now){
 if(now<week.startsAt)return 'pending';
 if(now>=week.endsAt)return 'closing';
 if(now>=week.reviewAt)return 'review';
 return 'active';
}
export function needsReminder(task,week,now){
 return weeklyPhase(week,now)==='review'&&task.deadline===week.endsAt&&(typeof task.done==='boolean'?!task.done:Number.isSafeInteger(task.done)&&Number.isSafeInteger(task.amount)&&task.done<task.amount);
}
