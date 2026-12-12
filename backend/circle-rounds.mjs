// Pure prototype; use opaque test IDs, never private prayer details.
export function createRounds(ids,target,peoplePerRound=2){
 if(!Array.isArray(ids)||ids.length<2||ids.length>20||new Set(ids).size!==ids.length||ids.some(id=>typeof id!=='string'||!id)||!Number.isSafeInteger(target)||target<1||target>1000000)throw Error('Invalid event');
 if(!Number.isSafeInteger(peoplePerRound)||peoplePerRound<1||peoplePerRound>ids.length)throw Error('Invalid round size');
 const rounds=[];
 for(let i=0;i<ids.length;i+=peoplePerRound)rounds.push({beneficiaries:ids.slice(i,i+peoplePerRound),target,total:0});
 return {peoplePerRound,rounds,current:0,finished:false,consents:[]};
}
export function advanceRound(event,amount){
 if(event.finished||!Number.isSafeInteger(amount)||amount<1)throw Error('Invalid progress');
 const rounds=event.rounds.map(r=>({...r}));
 const r=rounds[event.current];
 r.total=Math.min(r.target,r.total+amount);
 const done=r.total===r.target;
 const finished=done&&event.current===rounds.length-1;
 return {...event,rounds,current:done&&!finished?event.current+1:event.current,finished};
}
export function consentRestart(event,uid,agree){
 if(!event.finished||!event.rounds.some(r=>r.beneficiaries.includes(uid))||typeof agree!=='boolean')throw Error('Invalid consent');
 const consents=event.consents.filter(id=>id!==uid);
 if(agree)consents.push(uid);
 return {...event,consents,restartApproved:event.rounds.every(r=>r.beneficiaries.every(id=>consents.includes(id)))};
}
