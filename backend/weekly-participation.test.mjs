import test from 'node:test';
import assert from 'node:assert/strict';
import {openWeek,respond,addLateMember,acceptedMembers,invitationNotices} from './weekly-participation.mjs';
const start=Date.parse('2026-12-13T00:00:00+03:00');
test('weekly responses reset and deadline remains shared',()=>{
 let w=openWeek(null,['a','b'],start);
 w=respond(w,'a',true,start);
 w=respond(w,'b',false,start);
 w=addLateMember(w,'c',start+86400000,true);
 assert.deepEqual(acceptedMembers(w),['a']);
 assert.equal(w.endsAt,start+7*86400000);
 assert.equal(invitationNotices(w).length,3);
 const next=openWeek(w,['a','b','c'],w.endsAt);
 assert.deepEqual(acceptedMembers(next),[]);
 assert.throws(()=>openWeek(w,['a'],w.endsAt,true));
});
test('late membership requires authorization and open week',()=>{
 const w=openWeek(null,['a'],start);
 assert.throws(()=>addLateMember(w,'b',start,false));
 assert.throws(()=>addLateMember(w,'b',w.endsAt,true));
 assert.throws(()=>respond(w,'a',true,w.endsAt));
});
