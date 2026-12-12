import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createRounds} from './circle-rounds.mjs';
import {newHatim} from './hatim-policy.mjs';
import {updateHatimRound} from './rotating-hatim.mjs';
test('advance only after all thirty juz are completed',()=>{
 let state=createRounds(['a','b','c','d'],30),cuz=newHatim();
 for(let round=0;round<2;round++){
 for(let n=1;n<=30;n++){
 ({state,cuz}=updateHatimRound(state,cuz,'a',round,n,'claim'));
 ({state,cuz}=updateHatimRound(state,cuz,'a',round,n,'complete'));
 if(n<30)assert.equal(state.current,round);
 }
 if(round===0){assert.equal(state.current,1);assert.equal(cuz.every(c=>c.owner===null),true);assert.throws(()=>updateHatimRound(state,cuz,'a',0,1,'claim'));}
 }
 assert.equal(state.finished,true);
});
