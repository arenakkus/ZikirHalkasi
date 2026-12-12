import {sundaySchedule} from './weekly-cycle-policy.mjs';
export function openWeek(previous,memberIds,start,cycleFinished=false){
 const schedule=sundaySchedule(start);
 if(cycleFinished)throw Error('Owner must start a new cycle');
 if(previous&&start!==previous.endsAt)throw Error('Invalid renewal');
 const ids=[...new Set(memberIds)];
 if(ids.some(id=>typeof id!=='string'||!id))throw Error('Invalid member');
 return {...schedule,members:ids.map(uid=>({uid,response:'pending'}))};
}
export function respond(week,uid,accept,now){
 if(typeof accept!=='boolean'||now<week.startsAt||now>=week.endsAt||!week.members.some(m=>m.uid===uid))throw Error('Invalid response');
 return {...week,members:week.members.map(m=>m.uid===uid?{...m,response:accept?'accepted':'declined'}:m)};
}
export function addLateMember(week,uid,now,authorized){
 if(!authorized||typeof uid!=='string'||!uid||now<week.startsAt||now>=week.endsAt)throw Error('Forbidden');
 if(week.members.some(m=>m.uid===uid))return week;
 return {...week,members:[...week.members,{uid,response:'pending'}]};
}
export function acceptedMembers(week){return week.members.filter(m=>m.response==='accepted').map(m=>m.uid);}
export function invitationNotices(week){return week.members.map(m=>({uid:m.uid,id:'weekly_'+week.startsAt,title:'Yeni hafta',body:'Bu haftaki etkinliğe katılmak ister misiniz?'}));}
