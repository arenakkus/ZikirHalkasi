// Private test-only domain service. No public discovery or personal data.
// uid must be obtained from a verified token by the future transport.
export async function addZikr(db, circleId, uid, amount, operationId) {
 for(const id of [circleId,uid,operationId]) if(typeof id!=='string'||!/^[a-zA-Z0-9_-]{1,128}$/.test(id))throw Error('Invalid identifier');
 if(!Number.isSafeInteger(amount)||amount<1||amount>1000)throw Error('Invalid amount');
 const circle=db.collection('circles').doc(circleId);
 const member=circle.collection('members').doc(uid);
 const op=member.collection('operations').doc(operationId);
 return db.runTransaction(async tx=>{
  const c=await tx.get(circle),m=await tx.get(member),o=await tx.get(op);
  if(!c.exists||!m.exists||m.data().active!==true)throw Error('Forbidden');
  if(o.exists)return o.data().result;
  const {total,target,status}=c.data();
  if(status!=='active'||!Number.isSafeInteger(total)||!Number.isSafeInteger(target)||total<0||target<=total)throw Error('Inactive circle');
  const accepted=Math.min(amount,target-total);
  const result={accepted,total:total+accepted,completed:total+accepted===target};
  tx.update(circle,{total:result.total,status:result.completed?'completed':'active'});
  const contribution=m.data().contribution??0;
  if(!Number.isSafeInteger(contribution)||contribution<0||contribution>total)throw Error('Invalid contribution');
  tx.update(member,{contribution:contribution+accepted});
  tx.set(op,{result});
  return result;
 });
}
