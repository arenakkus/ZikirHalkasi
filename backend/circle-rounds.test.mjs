import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createRounds,advanceRound,consentRestart} from './circle-rounds.mjs';
test('each member receives exactly one turn, including odd groups',()=>{
 let e=createRounds(['a','b','c','d','e'],100);
 assert.deepEqual(e.rounds.map(r=>r.beneficiaries),[['a','b'],['c','d'],['e']]);
 e=advanceRound(e,120);assert.equal(e.current,1);assert.equal(e.rounds[0].total,100);
 e=advanceRound(e,100);e=advanceRound(e,100);assert.equal(e.finished,true);
 assert.throws(()=>advanceRound(e,1));
 for(const id of ['a','b','c','d'])e=consentRestart(e,id,true);
 assert.equal(e.restartApproved,false);
 e=consentRestart(e,'e',true);assert.equal(e.restartApproved,true);
 e=consentRestart(e,'a',false);assert.equal(e.restartApproved,false);
});
test('reject duplicate participants and premature restart',()=>{
 assert.throws(()=>createRounds(['a','a'],100));
 assert.throws(()=>consentRestart(createRounds(['a','b'],100),'a',true));
});

test('configurable beneficiary counts cover every member once',()=>{
 const ids=['a','b','c','d','e','f','g'];
 for(const size of [1,2,3,4,7]){
 const e=createRounds(ids,30,size);
 assert.equal(e.rounds.length,Math.ceil(ids.length/size));
 assert.deepEqual(e.rounds.flatMap(r=>r.beneficiaries),ids);
 assert.equal(e.peoplePerRound,size);
 }
 for(const size of [0,8,2.5])assert.throws(()=>createRounds(ids,30,size));
});
