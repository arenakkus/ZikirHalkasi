import test from 'node:test';
import assert from 'node:assert/strict';
import {openWeek,respond} from './weekly-participation.mjs';
import {planWeeklyNotices} from './weekly-notices.mjs';
const start=Date.parse('2026-12-13T00:00:00+03:00');
test('Friday reminders target unfinished tasks only and sent keys suppress repeats',()=>{
 const week=respond(openWeek(null,['a','b'],start),'a',true,start);
 const args={groupId:'g',cycleId:'c',owner:'o',week,now:week.reviewAt,tasks:[{groupId:'g',uid:'a',done:0,amount:1,deadline:week.endsAt},{groupId:'g',uid:'b',done:1,amount:1,deadline:week.endsAt}],hatims:[]};
 const notices=planWeeklyNotices(args);
 assert.deepEqual(notices.filter(n=>n.title==='Görev hatırlatması').map(n=>n.uid),['a']);
 assert.equal(planWeeklyNotices({...args,sent:notices.map(n=>n.key)}).length,0);
});
test('Saturday completed hatim notifies beneficiary and owner',()=>{
 const week=openWeek(null,['a'],start);
 const args={groupId:'g',cycleId:'c',owner:'o',week,now:week.endsAt-1000,tasks:[],hatims:[{id:'a',completed:Array.from({length:30},(_,i)=>i+1),prayerRecorded:false}]};
 assert.deepEqual(planWeeklyNotices(args).filter(n=>n.title==='Etkinlik güncellemesi').map(n=>n.uid),['a','o']);
});
