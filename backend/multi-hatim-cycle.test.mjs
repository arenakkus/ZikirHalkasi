import test from 'node:test';
import assert from 'node:assert/strict';
import {createCycle,changeAssignment,leaveMember,readyForPrayer,recordPrayer,carryForward,addMember} from './multi-hatim-cycle.mjs';
test('three hatims and half of fourth remain distinct',()=>{
 let s=createCycle(['a','b','c','d']);
 for(const id of ['a','b','c','d']){
 for(let n=1;n<=(id==='d'?15:30);n++){
 s=changeAssignment(s,id,n,'reader','claim');
 s=changeAssignment(s,id,n,'reader','complete');
 }}
 assert.deepEqual(readyForPrayer(s),['a','b','c']);
 for(const id of ['a','b','c'])s=recordPrayer(s,id);
 s=leaveMember(s,'d');
 assert.equal(carryForward(s)[0].completed.length,15);
 assert.equal(s.finished,false);
 for(let n=16;n<=30;n++){
 s=changeAssignment(s,'d',n,'reader','claim');
 s=changeAssignment(s,'d',n,'reader','complete');
 }
 assert.deepEqual(readyForPrayer(s),['d']);
 s=addMember(s,'e');
 s=recordPrayer(s,'d');
 assert.equal(s.finished,false);
});
test('cuz completion independent of order and duplicate rejected',()=>{
 let s=createCycle(['a']);
 s=changeAssignment(s,'a',25,'r','claim');
 s=changeAssignment(s,'a',25,'r','complete');
 assert.deepEqual(carryForward(s)[0].completed,[25]);
 assert.throws(()=>changeAssignment(s,'a',25,'r','complete'));
 assert.deepEqual(readyForPrayer(s),[]);
});
