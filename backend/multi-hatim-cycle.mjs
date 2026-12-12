// Pure prototype using synthetic identifiers. Persist state transactionally in production.
export function createCycle(ids){
 if(!Array.isArray(ids)||!ids.length||new Set(ids).size!==ids.length||ids.some(id=>typeof id!=='string'||!id))throw Error('Invalid members');
 return {entries:ids.map(entry),finished:false};
}
function entry(id){return {id,active:true,cuz:Array.from({length:30},(_,i)=>({number:i+1,owner:null,completed:false})),prayed:false};}
export function addMember(state,id){
 if(state.finished||typeof id!=='string'||!id||state.entries.some(e=>e.id===id))throw Error('Invalid member');
 return {...state,entries:[...state.entries,entry(id)]};
}
export function leaveMember(state,id){
 return {...state,entries:state.entries.map(e=>e.id===id?{...e,active:false}:e)};
}
export function retained(e){return e.active||e.cuz.some(c=>c.completed||c.owner!==null);}
export function changeAssignment(state,beneficiary,number,uid,action){
 if(state.finished||!Number.isInteger(number)||number<1||number>30||typeof uid!=='string'||!uid)throw Error('Invalid task');
 const e=state.entries.find(e=>e.id===beneficiary);
 if(!e||!retained(e))throw Error('Unavailable');
 const c=e.cuz[number-1];
 let next;
 if(action==='claim'&&!c.owner&&!c.completed)next={...c,owner:uid};
 else if(action==='complete'&&c.owner===uid&&!c.completed)next={...c,completed:true};
 else if(action==='release'&&c.owner===uid&&!c.completed)next={...c,owner:null};
 else throw Error('Forbidden');
 return {...state,entries:state.entries.map(x=>x===e?{...e,cuz:e.cuz.map(y=>y===c?next:y)}:x)};
}
export function readyForPrayer(state){
 return state.entries.filter(e=>!e.prayed&&e.cuz.every(c=>c.completed)).map(e=>e.id);
}
export function recordPrayer(state,id){
 if(!readyForPrayer(state).includes(id))throw Error('Not ready');
 const entries=state.entries.map(e=>e.id===id?{...e,prayed:true}:e);
 return {...state,entries,finished:entries.filter(retained).every(e=>e.prayed)};
}
export function carryForward(state){
 return state.entries.filter(e=>retained(e)&&!e.prayed).map(e=>({id:e.id,completed:e.cuz.filter(c=>c.completed).map(c=>c.number),remaining:e.cuz.filter(c=>!c.completed).map(c=>c.number)}));
}
