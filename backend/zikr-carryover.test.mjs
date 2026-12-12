import test from 'node:test';
import assert from 'node:assert/strict';
import {creditZikr,closeZikrSlot,remainingTarget} from './zikr-carryover.mjs';
const initial=()=>['a','b','c'].map(id=>({id,target:100000,total:0,prayerRecorded:false}));
test('75k Friday plus 10k Saturday closes at 85k',()=>{
 let s=creditZikr(initial(),75000).slots;
 assert.throws(()=>closeZikrSlot(s,'a'));
 s=creditZikr(s,10000).slots;
 s=closeZikrSlot(s,'a',{weeklyClosing:true});
 assert.equal(s[0].prayerAmount,85000);
 assert.equal(s[1].total,0);
});
test('early full target and later contributions carry forward',()=>{
 let s=creditZikr(initial(),100000).slots;
 s=closeZikrSlot(s,'a');
 s=creditZikr(s,15000).slots;
 assert.equal(s[0].prayerAmount,100000);
 assert.equal(s[1].total,15000);
 assert.equal(remainingTarget(s[1]),85000);
 assert.throws(()=>closeZikrSlot(s,'a'));
});
test('surplus across multiple targets is conserved',()=>{
 const r=creditZikr(initial(),315000);
 assert.equal(r.slots.reduce((n,s)=>n+s.total,0)+r.unallocated,315000);
 assert.equal(r.unallocated,15000);
});
