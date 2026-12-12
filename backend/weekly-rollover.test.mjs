import test from 'node:test';
import assert from 'node:assert/strict';
import {planRollover} from './weekly-rollover.mjs';
import {openWeek} from './weekly-participation.mjs';
const start=Date.parse('2026-12-13T00:00:00+03:00');
const base=()=>({owner:'o',cycleId:'c',memberIds:['a','b'],week:openWeek(null,['a','b'],start),tasks:[],hatims:[],zikrSlots:[]});
test('partial zikr waits for prayer at closure',()=>{
 const s=base();s.zikrSlots=[{id:'a',target:100000,total:85000,prayerRecorded:false}];
 assert.equal(planRollover(s,start).status,'notDue');
 assert.equal(planRollover(s,s.week.endsAt).status,'awaitingPrayer');
});
test('surplus after early prayer survives renewal',()=>{
 const s=base();s.zikrSlots=[{id:'a',target:100000,total:100000,prayerRecorded:true},{id:'b',target:100000,total:15000,prayerRecorded:false}];
 s.zikrPrayerWeek=s.week.startsAt;
 s.tasks=[{id:'t',amount:20,done:10,deadline:s.week.endsAt}];
 const r=planRollover(s,s.week.endsAt);
 assert.equal(r.status,'renewed');
 assert.equal(r.state.zikrSlots[1].total,15000);
 assert.equal(r.state.tasks[0].overdue,true);
 assert.equal(r.notices.length,2);
});
test('completed cycle waits for owner',()=>{
 const s=base();s.zikrSlots=[{id:'a',target:100000,total:85000,prayerRecorded:true}];
 assert.equal(planRollover(s,s.week.endsAt).status,'awaitingOwner');
});

test('next week partial carry is eligible for closing prayer',()=>{
 const s=base();
 s.zikrPrayerWeek=s.week.startsAt-7*86400000;
 s.zikrSlots=[{id:'a',target:100000,total:100000,prayerRecorded:true},{id:'b',target:100000,total:85000,prayerRecorded:false}];
 assert.equal(planRollover(s,s.week.endsAt).status,'awaitingPrayer');
});
