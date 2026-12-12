import {transitionNotices} from './event-notices.mjs';
import {updateHatimRound} from './rotating-hatim.mjs';
import {advanceRound,consentRestart} from './circle-rounds.mjs';
// Test-only backend; identity must be verified before invocation.
export async function updateEvent(db,id,uid,command){
 for(const v of [id,uid,command.operationId])if(typeof v!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(v))throw Error('Invalid identifier');
 const ref=db.collection('rotatingEvents').doc(id);
 const member=ref.collection('members').doc(uid);
 const op=member.collection('operations').doc(command.operationId);
 return db.runTransaction(async tx=>{
 const e=await tx.get(ref),m=await tx.get(member),o=await tx.get(op);
 if(!e.exists||!m.exists||m.data().active!==true)throw Error('Forbidden');
 if(o.exists)return o.data().result;
 if(e.data().archived)throw Error('Archived event');
 if(!e.data().state.rounds.some(r=>r.beneficiaries.includes(uid)))throw Error('Forbidden');
 const state=e.data().state;
 let next;
 let extra={};
 if(command.type==='progress'){
 if(e.data().kind!=='zikr'||command.round!==state.current||!Number.isSafeInteger(command.amount)||command.amount<1||command.amount>1000)throw Error('Invalid progress');
 next=advanceRound(state,command.amount);
 }else if(command.type==='hatim'){
 if(e.data().kind!=='hatim')throw Error('Invalid event kind');
 const updated=updateHatimRound(state,e.data().cuz,uid,command.round,command.number,command.action);
 next=updated.state;extra={cuz:updated.cuz};
 }else if(command.type==='consent'){next=consentRestart(state,uid,command.agree);}
 else throw Error('Invalid command');
 const result={current:next.current,finished:next.finished,restartApproved:next.restartApproved===true,total:next.rounds[next.current].total,target:next.rounds[next.current].target};
 for(const n of transitionNotices(state,next)){
 const notice=ref.collection('members').doc(n.uid).collection('notices').doc(n.type+'_'+next.current);
 tx.create(notice,{type:n.type,title:n.title,body:n.body});
 }
 tx.update(ref,{state:next,...extra});
 tx.create(op,{result});
 return result;
 });
}
