import {eventView} from './event-view.mjs';
export async function readProgress(db,id,uid){
 if(![id,uid].every(v=>typeof v==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(v)))throw Error('Invalid input');
 const ref=db.collection('rotatingEvents').doc(id);
 return db.runTransaction(async tx=>{
 const e=await tx.get(ref),m=await tx.get(ref.collection('members').doc(uid));
 if(!e.exists||!m.exists||m.data().active!==true)throw Error('Forbidden');
 const event=e.data(),members=Object.create(null);
 for(const id of event.state.rounds.flatMap(r=>r.beneficiaries)){
 const doc=await tx.get(ref.collection('members').doc(id));
 if(doc.exists)members[id]=doc.data();
 }
 return {...eventView(event,members,uid),restart:{approved:event.state.restartApproved===true,myConsent:event.state.consents.includes(uid),count:event.state.consents.length},cuz:event.kind==='hatim'?event.cuz.map(c=>({number:c.number,completed:c.completed,claimed:!!c.owner,mine:c.owner===uid})):[]};
 });
}
