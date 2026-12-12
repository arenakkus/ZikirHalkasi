import {invitationNotices} from './weekly-participation.mjs';
import {reminderRecipients} from './weekly-task-ledger.mjs';
import {prayerReady,cycleFinished} from './weekly-hatim-cycle.mjs';
// Server-side planning only. Persist keys atomically before delivery.
export function planWeeklyNotices({groupId,cycleId,owner,week,tasks,hatims,now,sent=[]}){
 const notices=[];
 const add=(uid,key,title,body)=>notices.push({uid,key:JSON.stringify([groupId,cycleId,uid,key]),title,body});
 if(now>=week.startsAt&&now<week.endsAt){
 for(const n of invitationNotices(week))if(week.members.some(m=>m.uid===n.uid&&m.response==='pending'))add(n.uid,n.id,n.title,n.body);
 if(now>=week.reviewAt)for(const uid of reminderRecipients(tasks,groupId,now))add(uid,'reminder_'+week.startsAt,'Görev hatırlatması','Tamamlanmamış görevlerinizi uygulamadan kontrol edebilirsiniz.');
 }
 for(const uid of prayerReady(hatims)){
 add(uid,'prayer_ready','Etkinlik güncellemesi','Niyet sıranızla ilgili güncellemeyi uygulamada görebilirsiniz.');
 add(owner,'prayer_ready_'+uid,'Etkinlik güncellemesi','Tamamlanan bir hatim bulunuyor.');
 }
 if(cycleFinished(hatims))add(owner,'cycle_finished','Döngü tamamlandı','Yeni bir döngü başlatmak ister misiniz?');
 return notices.filter(n=>!sent.includes(n.key));
}
