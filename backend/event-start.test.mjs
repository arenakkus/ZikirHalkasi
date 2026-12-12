import {test} from 'node:test';
import assert from 'node:assert/strict';
import {prepareEvent} from './event-start.mjs';
const group={owner:'a',memberIds:['a','b','c','d','e']};
test('owner only and no overlapping event',()=>{
 assert.throws(()=>prepareEvent(group,'b','hatim',30,3));
 assert.throws(()=>prepareEvent({...group,activeEvent:'existing'},'a','hatim',30,3));
});
test('all members included once with configurable size',()=>{
 const e=prepareEvent(group,'a','hatim',100,3);
 assert.deepEqual(e.state.rounds.map(r=>r.beneficiaries.length),[3,2]);
 assert.deepEqual(e.state.rounds.flatMap(r=>r.beneficiaries).sort(),group.memberIds);
 assert.equal(e.cuz.length,30);
 assert.equal(e.state.rounds[0].target,30);
});
