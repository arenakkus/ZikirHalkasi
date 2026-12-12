import {prepareEvent} from './event-start.mjs';
// Prototype only: authenticated identity required at transport.
export async function restartEvent(db,groupId,uid,previousId,kind,target,peoplePerRound){
 for(const id of [groupId,uid,previousId])if(typeof id!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(id))throw Error('Invalid identifier');
 const group=db.collection('groups').doc(groupId);
 const previous=db.collection('rotatingEvents').doc(previousId);
 const next=db.collection('rotatingEvents').doc();
 return db.runTransaction(async tx=>{
 const g=await tx.get(group),p=await tx.get(previous);
 if(!g.exists||!p.exists)throw Error('Not found');
 const data=g.data(),old=p.data();
 if(data.owner!==uid||data.activeEvent!==previousId||old.groupId!==groupId||!old.state.finished||old.archived)throw Error('Forbidden');
 const ids=old.state.rounds.flatMap(r=>r.beneficiaries);
 if(!ids.every(id=>old.state.consents.includes(id))||ids.length!==data.memberIds.length||!ids.every(id=>data.memberIds.includes(id)))throw Error('Consent required');
 const event=prepareEvent({...data,activeEvent:null},uid,kind,target,peoplePerRound);
 tx.create(next,{...event,groupId,previousId});
 for(const id of ids)tx.create(next.collection('members').doc(id),{active:true});
 tx.update(previous,{archived:true,nextEventId:next.id});
 tx.update(group,{activeEvent:next.id});
 return {eventId:next.id};
 });
}
