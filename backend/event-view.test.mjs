import {test} from 'node:test';
import assert from 'node:assert/strict';
import {eventView} from './event-view.mjs';
import {createRounds} from './circle-rounds.mjs';
test('member sees own turn without private details',()=>{
 const event={kind:'zikr',state:createRounds(['a','b','c'],100,2)};
 const members={a:{active:true,intentionTitle:'Ailem için dua',privatePrayer:'secret'},b:{active:true,intentionTitle:'private text'},c:{active:true}};
 const view=eventView(event,members,'c');
 assert.equal(view.myTurn,2);
 assert.equal(view.rounds[0].beneficiaries[0].title,'Ailem için dua');
 assert.equal(view.rounds[0].beneficiaries[1].title,'Genel niyet');
 assert.equal(view.rounds[1].beneficiaries[0].isMe,true);
 assert.equal(JSON.stringify(view).includes('secret'),false);
 assert.throws(()=>eventView(event,members,'outsider'));
});
