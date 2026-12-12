import test from 'node:test';
import assert from 'node:assert/strict';
import {addBeneficiary,leaveCycle,completeCuz,prayerReady,recordPrayer,nextWeek,cycleFinished} from './weekly-hatim-cycle.mjs';
test('three complete hatims and half carried forward',()=>{
 let c=['a','b','c','d'].reduce(addBeneficiary,[]);
 for(const id of ['a','b','c'])for(let n=30;n>=1;n--)c=completeCuz(c,id,n);
 for(let n=1;n<=15;n++)c=completeCuz(c,'d',n);
 assert.deepEqual(prayerReady(c),['a','b','c']);
 for(const id of prayerReady(c))c=recordPrayer(c,id);
 c=nextWeek(leaveCycle(c,'d'));
 assert.equal(c[3].completed.length,15);
 assert.equal(c[3].active,false);
 c=completeCuz(c,'d',15);
 assert.equal(c[3].completed.length,15);
 for(let n=16;n<=30;n++)c=completeCuz(c,'d',n);
 assert.deepEqual(prayerReady(c),['d']);
 assert.equal(cycleFinished(recordPrayer(c,'d')),true);
});
test('late member and independent completion',()=>{
 let c=addBeneficiary(addBeneficiary([],'a'),'b');
 c=completeCuz(c,'a',25);
 c=addBeneficiary(c,'c');
 assert.deepEqual(c[0].completed,[25]);
 assert.equal(c.length,3);
 assert.throws(()=>recordPrayer(c,'a'));
});
