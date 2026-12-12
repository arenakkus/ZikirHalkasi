import {applyWeekly} from './weekly-engine.mjs';
import {planRollover} from './weekly-rollover.mjs';
// Test-only adapter. Actor must come from verified authentication, never request body.
export function weeklyStore(db,{enabled=false}={}){
 const valid=v=>typeof v==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(v);
 return {
 async update(groupId,actor,operationId,command){
 if(!enabled||![groupId,actor,operationId].every(valid))throw Error('Unavailable');
 const ref=db.collection('weeklyCycles').doc(groupId);
 const op=ref.collection('actors').doc(actor).collection('operations').doc(operationId);
 return db.runTransaction(async tx=>{
 const snap=await tx.get(ref), prior=await tx.get(op);
 if(!snap.exists)throw Error('Unavailable');
 const state=snap.data();
 if(actor!==state.owner&&!state.memberIds.includes(actor))throw Error('Forbidden');
 if(prior.exists)return {accepted:true};
 const now=Date.now();
 if(command.type==='claim'&&!(actor===state.owner&&command.exception===true)){
 const memberships=await tx.get(db.collection('weeklyCycles').where('memberIds','array-contains',actor));
 if(memberships.docs.some(d=>(d.data().tasks??[]).some(t=>t.uid===actor&&t.deadline<=now&&t.done<t.amount)))throw Error('Outstanding tasks');
 }
 const next=applyWeekly(state,actor,command,now);
 tx.set(ref,next);
 tx.create(op,{accepted:true});
 return {accepted:true};
 });
 },
 async rollover(groupId){
 if(!enabled||!valid(groupId))throw Error('Unavailable');
 const ref=db.collection('weeklyCycles').doc(groupId);
 return db.runTransaction(async tx=>{
 const snap=await tx.get(ref);
 if(!snap.exists)throw Error('Unavailable');
 const result=planRollover(snap.data(),Date.now());
 if(result.status==='notDue')return result.status;
 const entries=result.notices.map(n=>({n,ref:ref.collection('outbox').doc(encodeURIComponent(JSON.stringify([n.uid,n.id])))}));
 const existing=await Promise.all(entries.map(e=>tx.get(e.ref)));
 tx.set(ref,result.state);
 entries.forEach((e,i)=>{if(!existing[i].exists)tx.create(e.ref,{...e.n,status:'pending'});});
 return result.status;
 });
 }
 };
}
