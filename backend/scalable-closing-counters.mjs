import {weeklyPrayerAmount} from './scalable-zikr-allocation.mjs';
export function calculateClosingCounters({kind,intentions,contributions},weeklyClosing=false){
 if(!['hatim','zikr'].includes(kind)||!Array.isArray(intentions)||!Array.isArray(contributions))throw Error('Invalid snapshot');
 let openIntentions=0,readyPrayers=0,pendingAllocations=0;
 for(const slot of intentions){
 if(typeof slot.prayerRecorded!=='boolean')throw Error('Invalid intention');
 if(slot.prayerRecorded)continue;
 openIntentions++;
 if(kind==='hatim'){
 if(!Number.isInteger(slot.completedCount)||slot.completedCount<0||slot.completedCount>30)throw Error('Invalid count');
 if(slot.completedCount===30)readyPrayers++;
 }else if(weeklyPrayerAmount(slot,weeklyClosing)>0)readyPrayers++;
 }
 for(const entry of contributions){
 const remaining=entry.remaining??entry.amount;
 if(!Number.isSafeInteger(remaining)||remaining<0||typeof entry.allocated!=='boolean'||(entry.allocated&&entry.remaining!==0))throw Error('Invalid contribution');
 if(!entry.allocated&&remaining>0)pendingAllocations++;
 }
 return {openIntentions,readyPrayers,pendingAllocations};
}
