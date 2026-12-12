import test from 'node:test';
import assert from 'node:assert/strict';
import {weeklyPrayerAmount} from './scalable-zikr-allocation.mjs';
test('partial amount only eligible at weekly closing',()=>{
 const slot={total:85000,target:100000,prayerRecorded:false};
 assert.equal(weeklyPrayerAmount(slot,false),0);
 assert.equal(weeklyPrayerAmount(slot,true),85000);
});
test('full target eligible early, recorded prayer cannot repeat',()=>{
 const slot={total:100000,target:100000,prayerRecorded:false};
 assert.equal(weeklyPrayerAmount(slot,false),100000);
 assert.equal(weeklyPrayerAmount({...slot,prayerRecorded:true},true),0);
});
test('empty slot not eligible',()=>assert.equal(weeklyPrayerAmount({total:0,target:100000},true),0));
