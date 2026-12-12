import test from 'node:test';
import assert from 'node:assert/strict';
import {stripIntentionIdentity,cleanIntentionIdentity} from './privacy-v2-intention-cleanup.mjs';
test('remove both direct identifiers without changing progress',()=>{
 const original={uid:'a',prayerRecordedBy:'a',order:2,target:10000,total:7500,completedCount:0,prayerRecorded:true,prayerAmount:7500};
 const {uid,prayerRecordedBy,...expected}=original;
 assert.deepEqual(stripIntentionIdentity(original,'a'),expected);
 assert.equal(original.uid,'a');
});
test('preserve other member identity',()=>{
 assert.deepEqual(stripIntentionIdentity({uid:'b',prayerRecordedBy:'a',total:10},'a'),{uid:'b',total:10});
});
test('disabled cleanup rejects before database access',async()=>{
 await assert.rejects(cleanIntentionIdentity(null,{uid:'a',groupId:'g'}),/Blocked/);
});
