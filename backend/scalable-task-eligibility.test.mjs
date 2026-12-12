import test from 'node:test';
import assert from 'node:assert/strict';
import {canClaimTask,isOutstanding} from './scalable-task-eligibility.mjs';
test('outstanding tasks block claims except authorized manager assignment',()=>{
 const s={activeMember:true,accepted:true,outstanding:1,actor:'member',owner:'owner'};
 assert.equal(canClaimTask(s),false);
 assert.equal(canClaimTask({...s,exception:true}),false);
 assert.equal(canClaimTask({...s,actor:'owner',exception:true}),true);
 assert.equal(canClaimTask({...s,outstanding:0}),true);
 assert.equal(canClaimTask({...s,accepted:false,actor:'owner',exception:true}),false);
});
test('unfinished tasks become outstanding at deadline',()=>{
 assert.equal(isOutstanding({deadline:100,done:false},99),false);
 assert.equal(isOutstanding({deadline:100,done:false},100),true);
 assert.equal(isOutstanding({deadline:100,done:true},100),false);
 assert.equal(isOutstanding({deadline:100,done:5,amount:10},100),true);
});
