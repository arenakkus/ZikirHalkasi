import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createRounds,advanceRound} from './circle-rounds.mjs';
import {transitionNotices} from './event-notices.mjs';
test('notify only next beneficiaries on transition and all on completion',()=>{
 const a=createRounds(['a','b','c'],10);
 assert.deepEqual(transitionNotices(a,advanceRound(a,1)),[]);
 const b=advanceRound(a,10);
 assert.deepEqual(transitionNotices(a,b).map(n=>n.uid),['c']);
 const c=advanceRound(b,10);
 assert.deepEqual(transitionNotices(b,c).map(n=>n.uid),['a','b','c']);
 assert.deepEqual(transitionNotices(c,c),[]);
});
