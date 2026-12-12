import {prepareEvent} from './event-start.mjs';
const valid=s=>typeof s==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(s);
// Prototype only; trusted transport must verify identity and eligibility.
export async function createGroup(db,uid){
 if(!valid(uid))throw Error('Invalid identity');
 const ref=db.collection('groups').doc();
 await db.runTransaction(async tx=>{tx.create(ref,{owner:uid,memberIds:[uid],activeEvent:null,private:true});});
 return {groupId:ref.id};
}
export async function startGroupEvent(db,groupId,uid,kind,target,peoplePerRound){
 if(!valid(groupId)||!valid(uid))throw Error('Invalid input');
 const group=db.collection('groups').doc(groupId);
 const ref=db.collection('rotatingEvents').doc();
 return db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists)throw Error('Not found');
 const data=g.data();
 const event=prepareEvent(data,uid,kind,target,peoplePerRound);
 tx.create(ref,{...event,groupId,archived:false});
 for(const id of data.memberIds)tx.create(ref.collection('members').doc(id),{active:true});
 tx.update(group,{activeEvent:ref.id});
 return {eventId:ref.id};
 });
}
