import {weeklyClock} from './scalable-weekly-clock.mjs';
export function planScalableRenewal({week,openIntentions,readyPrayers,pendingAllocations},now){
 for(const n of [openIntentions,readyPrayers,pendingAllocations])if(!Number.isSafeInteger(n)||n<0)throw Error('Invalid count');
 if(now<week.endsAt)return {status:'active'};
 if(pendingAllocations>0)return {status:'awaitingAllocation'};
 if(readyPrayers>0)return {status:'awaitingPrayer'};
 if(openIntentions===0)return {status:'awaitingOwner'};
 return {status:'renew',week:weeklyClock(week.endsAt)};
}
export function planNewCycle({owner,actor,openIntentions,readyPrayers,pendingAllocations},now){
 if(!owner||actor!==owner||openIntentions!==0||readyPrayers!==0||pendingAllocations!==0)throw Error('Forbidden');
 return {week:weeklyClock(now),status:'initializing'};
}
