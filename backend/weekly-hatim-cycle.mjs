export function addBeneficiary(cycle,id){
 if(typeof id!=='string'||!id)throw Error('Invalid beneficiary');
 if(cycle.some(h=>h.id===id))return cycle;
 return [...cycle,{id,active:true,completed:[],prayerRecorded:false}];
}
export function leaveCycle(cycle,id){
 return cycle.flatMap(h=>h.id!==id?[h]:h.completed.length>0?[{...h,active:false}]:[]);
}
export function completeCuz(cycle,id,number){
 if(!Number.isInteger(number)||number<1||number>30)throw Error('Invalid cuz');
 if(!cycle.some(h=>h.id===id))throw Error('Unknown beneficiary');
 return cycle.map(h=>h.id!==id||h.completed.includes(number)?h:{...h,completed:[...h.completed,number].sort((a,b)=>a-b)});
}
export function prayerReady(cycle){return cycle.filter(h=>h.completed.length===30&&!h.prayerRecorded).map(h=>h.id);}
export function recordPrayer(cycle,id){
 if(!prayerReady(cycle).includes(id))throw Error('Prayer not ready');
 return cycle.map(h=>h.id===id?{...h,prayerRecorded:true}:h);
}
export function nextWeek(cycle){return cycle.map(h=>({...h,completed:[...h.completed]}));}
export function cycleFinished(cycle){return cycle.length>0&&cycle.every(h=>h.prayerRecorded);}
