// Notification intents only; no delivery or device tokens.
// Generic lock-screen text avoids revealing religious intentions.
export function transitionNotices(before,after){
 if(before.finished)return [];
 if(after.finished)return after.rounds.flatMap(r=>r.beneficiaries).map(uid=>({uid,type:'event_completed',title:'Etkinlik güncellemesi',body:'Etkinliğiniz tamamlandı. Ayrıntıları uygulamada görebilirsiniz.'}));
 if(after.current===before.current)return [];
 return after.rounds[after.current].beneficiaries.map(uid=>({uid,type:'turn_started',title:'Etkinlik güncellemesi',body:'Sıranız geldi. Ayrıntıları uygulamada görebilirsiniz.'}));
}
