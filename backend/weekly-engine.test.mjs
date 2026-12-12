import test from 'node:test';
import assert from 'node:assert/strict';
import {applyWeekly} from './weekly-engine.mjs';
import {openWeek} from './weekly-participation.mjs';
import {addBeneficiary} from './weekly-hatim-cycle.mjs';
test('claim, complete, renew and preserve completed cüz',()=>{
 const start=Date.parse('2026-12-13T00:00:00+03:00');
 let s={owner:'o',groupId:'g',memberIds:['a','o'],week:openWeek(null,['a','o'],start),tasks:[],hatims:addBeneficiary([],'a')};
 const act=(actor,command,now=start)=>{s=applyWeekly(s,actor,command,now);};
 act('a',{type:'respond',accept:true});
 act('a',{type:'claim',task:{id:'t',kind:'hatim',hatimId:'a',cuz:25,amount:1}});
 assert.throws(()=>act('a',{type:'claim',task:{id:'t2',kind:'hatim',hatimId:'a',cuz:25,amount:1}}));
 assert.throws(()=>act('o',{type:'complete',id:'t'}));
 act('a',{type:'complete',id:'t'});
 assert.deepEqual(s.hatims[0].completed,[25]);
 act('o',{type:'renew'},s.week.endsAt);
 assert.deepEqual(s.hatims[0].completed,[25]);
 assert.equal(s.week.members[0].response,'pending');
});
