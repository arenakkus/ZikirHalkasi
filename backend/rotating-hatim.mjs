import {newHatim,changeCuz,progress} from './hatim-policy.mjs';
import {advanceRound} from './circle-rounds.mjs';
export function updateHatimRound(event,cuz,uid,round,number,action){
 if(event.finished||round!==event.current||!event.rounds.some(r=>r.beneficiaries.includes(uid)))throw Error('Forbidden');
 if(event.rounds[round].target!==30)throw Error('Invalid hatim target');
 const next=changeCuz(cuz,number,uid,action);
 const delta=progress(next).completed-progress(cuz).completed;
 const state=delta>0?advanceRound(event,delta):event;
 return {state,cuz:state.current!==round?newHatim():next};
}
