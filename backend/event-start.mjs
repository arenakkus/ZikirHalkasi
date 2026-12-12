import {randomInt} from 'node:crypto';
import {createRounds} from './circle-rounds.mjs';
import {newHatim} from './hatim-policy.mjs';
// Prototype: authenticated owner identity must be supplied by trusted transport.
export function prepareEvent(group,uid,kind,target,peoplePerRound){
 if(group.owner!==uid||group.activeEvent)throw Error('Forbidden');
 if(!['zikr','hatim'].includes(kind))throw Error('Invalid kind');
 const ids=[...group.memberIds];
 for(let i=ids.length-1;i>0;i--){const j=randomInt(i+1);[ids[i],ids[j]]=[ids[j],ids[i]];}
 const state=createRounds(ids,kind==='hatim'?30:target,peoplePerRound);
 return {kind,state,...(kind==='hatim'?{cuz:newHatim()}:{})};
}
