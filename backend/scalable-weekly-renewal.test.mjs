import test from 'node:test';
import assert from 'node:assert/strict';
import {weeklyClock} from './scalable-weekly-clock.mjs';
import {planScalableRenewal,planNewCycle} from './scalable-weekly-renewal.mjs';
const week=weeklyClock(Date.parse('2026-12-12T21:00:00Z'));
const state={week,openIntentions:2,readyPrayers:0,pendingAllocations:0};
test('renewal waits for deadline and pending work',()=>{
 assert.equal(planScalableRenewal(state,week.endsAt-1).status,'active');
 assert.equal(planScalableRenewal({...state,pendingAllocations:1},week.endsAt).status,'awaitingAllocation');
 assert.equal(planScalableRenewal({...state,readyPrayers:1},week.endsAt).status,'awaitingPrayer');
 assert.equal(planScalableRenewal(state,week.endsAt).week.startsAt,week.endsAt);
});
test('finished cycle waits for owner',()=>{
 assert.equal(planScalableRenewal({...state,openIntentions:0},week.endsAt).status,'awaitingOwner');
 const s={owner:'a',actor:'b',openIntentions:0,readyPrayers:0,pendingAllocations:0};
 assert.throws(()=>planNewCycle(s,week.endsAt));
 assert.equal(planNewCycle({...s,actor:'a'},week.endsAt).status,'initializing');
});
