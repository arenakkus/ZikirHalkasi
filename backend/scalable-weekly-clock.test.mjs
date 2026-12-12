import test from 'node:test';
import assert from 'node:assert/strict';
import {weeklyClock,weeklyPhase,needsReminder} from './scalable-weekly-clock.mjs';
test('Sunday midnight Turkey time starts week',()=>{
 const start=Date.parse('2026-12-12T21:00:00Z');
 const w=weeklyClock(start);
 assert.equal(w.startsAt,start);
 assert.equal(weeklyPhase(w,w.reviewAt-1),'active');
 assert.equal(weeklyPhase(w,w.reviewAt),'review');
 assert.equal(weeklyPhase(w,w.endsAt-1),'review');
 assert.equal(weeklyPhase(w,w.endsAt),'closing');
 assert.equal(weeklyClock(w.endsAt).startsAt,w.endsAt);
});
test('only unfinished current tasks eligible during review',()=>{
 const w=weeklyClock(Date.parse('2026-12-12T21:00:00Z'));
 assert.equal(needsReminder({deadline:w.endsAt,done:false},w,w.reviewAt),true);
 assert.equal(needsReminder({deadline:w.endsAt,done:true},w,w.reviewAt),false);
 assert.equal(needsReminder({deadline:w.endsAt,done:5,amount:10},w,w.reviewAt),true);
 assert.equal(needsReminder({deadline:w.endsAt,done:false},w,w.endsAt),false);
});
