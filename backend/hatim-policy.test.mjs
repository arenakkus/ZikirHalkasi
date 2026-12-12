import {test} from 'node:test';
import assert from 'node:assert/strict';
import {newHatim,changeCuz,progress} from './hatim-policy.mjs';
test('exclusive assignment and release',()=>{
 let c=changeCuz(newHatim(),1,'a','claim');
 assert.throws(()=>changeCuz(c,1,'b','claim'));
 assert.throws(()=>changeCuz(c,1,'b','complete'));
 c=changeCuz(c,1,'a','release');
 assert.equal(changeCuz(c,1,'b','claim')[0].owner,'b');
});
test('complete all thirty',()=>{
 let c=newHatim();
 for(let n=1;n<=30;n++){c=changeCuz(c,n,'a','claim');c=changeCuz(c,n,'a','complete');}
 assert.deepEqual(progress(c),{completed:30,remaining:0,finished:true});
 assert.throws(()=>changeCuz(c,1,'a','release'));
});
