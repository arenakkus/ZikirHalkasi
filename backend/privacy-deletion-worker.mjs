// Trusted worker only. No production adapters are installed yet.
// Every adapter must be idempotent, scoped to uid and verify its own completion.
export const deletionStages=Object.freeze([
 'revokeAccess','removeNotificationBindings','resolveGroupOwnership',
 'anonymizeSharedRecords','removePersonalTasks','removeProfileAndMedia',
 'resolveLegalRetention','removePersonalRecords','deleteAuthIdentity'
]);
export async function advanceAccountDeletion(db,uid,adapters,{enabled=false}={}){
 if(!enabled||typeof uid!=='string'||!uid||uid.includes('/'))throw new Error('Disabled or invalid');
 if(deletionStages.some(stage=>typeof adapters?.[stage]!=='function'))throw new Error('Incomplete deletion adapters');
 const ref=db.collection('privacyRequests').doc(uid).collection('requests').doc('deleteAccount');
 const snapshot=await ref.get();
 if(!snapshot.exists)throw new Error('No request');
 const state=snapshot.data();
 if(state.status==='completed')return {status:'completed'};
 if(!['pending','processing'].includes(state.status))throw new Error('Invalid state');
 const index=state.stageIndex??0;
 if(!Number.isInteger(index)||index<0||index>=deletionStages.length)throw new Error('Invalid stage');
 const stage=deletionStages[index];
 // Deployment must serialize jobs per uid. Adapters must tolerate retries.
 await db.runTransaction(async tx=>{
 const current=await tx.get(ref);
 if(!current.exists||!['pending','processing'].includes(current.data().status)||(current.data().stageIndex??0)!==index)throw new Error('State changed');
 tx.update(ref,{status:'processing',stageIndex:index,updatedAt:Date.now()});
 });
 const result=await adapters[stage](uid);
 if(result?.verified!==true)throw new Error('Stage not verified');
 return db.runTransaction(async tx=>{
 const current=await tx.get(ref);
 if(current.data()?.stageIndex!==index||current.data()?.status!=='processing')throw new Error('State changed');
 const completed=index+1===deletionStages.length;
 tx.update(ref,{stageIndex:index+1,status:completed?'completed':'processing',updatedAt:Date.now()});
 return {status:completed?'completed':'processing',stage};
 });
}
// Before deployment: implement all adapters, deny new writes after revocation,
// serialize jobs, define request receipt retention, and test every collection.
