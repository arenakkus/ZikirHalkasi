import test from 'node:test';
import assert from 'node:assert/strict';
import {calculateClosingCounters} from './scalable-closing-counters.mjs';
test('partial zikr becomes prayer ready at weekly close',()=>{
 const snapshot={kind:'zikr',intentions:[{target:100000,total:85000,prayerRecorded:false}],contributions:[]};
 assert.equal(calculateClosingCounters(snapshot,false).readyPrayers,0);
 assert.deepEqual(calculateClosingCounters(snapshot,true),{openIntentions:1,readyPrayers:1,pendingAllocations:0});
});
test('pending contribution and completed hatim remain visible',()=>{
 assert.deepEqual(calculateClosingCounters({kind:'hatim',intentions:[{completedCount:30,prayerRecorded:false}],contributions:[]}),{openIntentions:1,readyPrayers:1,pendingAllocations:0});
 assert.equal(calculateClosingCounters({kind:'zikr',intentions:[],contributions:[{amount:15000,allocated:false}]}).pendingAllocations,1);
});
