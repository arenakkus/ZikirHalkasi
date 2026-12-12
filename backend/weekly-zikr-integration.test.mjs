import test from 'node:test';
import assert from 'node:assert/strict';
import {applyWeekly} from './weekly-engine.mjs';
import {openWeek} from './weekly-participation.mjs';
test('partial zikr closes at actual weekly total',()=>{
 const start=Date.parse('2026-12-13T00:00:00+03:00');
 let s={owner:'o',groupId:'g',memberIds:['a'],week:openWeek(null,['a'],start),tasks:[],hatims:[],zikrSlots:[{id:'a',target:100000,total:0,prayerRecorded:false}]};
 s=applyWeekly(s,'a',{type:'respond',accept:true},start);
 s=applyWeekly(s,'a',{type:'claim',task:{id:'t',kind:'zikr',amount:100000}},start);
 s=applyWeekly(s,'a',{type:'complete',id:'t',amount:75000},start+5*86400000);
 assert.throws(()=>applyWeekly(s,'o',{type:'zikrPrayer',id:'a'},start+5*86400000));
 s=applyWeekly(s,'a',{type:'complete',id:'t',amount:10000},start+6*86400000);
 s=applyWeekly(s,'o',{type:'zikrPrayer',id:'a'},s.week.endsAt);
 assert.equal(s.zikrSlots[0].prayerAmount,85000);
 assert.equal(s.tasks[0].done,85000);
});
