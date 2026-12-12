// Trusted backend only. Caller must authenticate the user and verify eligibility.
const actions=Object.freeze({kvkk:'read',religiousData:'read',privacy:'read',terms:'accept',community:'accept',retention:'read'});
export async function recordLegalAcknowledgement(db,{uid,kind,version,action},{enabled=false}={}){
 if(!enabled||typeof uid!=='string'||!uid||uid.includes('/')||!Object.hasOwn(actions,kind)||actions[kind]!==action||!Number.isSafeInteger(version)||version<1)throw new Error('Invalid or disabled');
 const published=db.collection('legalPublished').doc(kind);
 const record=db.collection('legalAcknowledgements').doc(uid).collection('records').doc(kind+'_'+version);
 return db.runTransaction(async tx=>{
 const current=await tx.get(published),previous=await tx.get(record);
 if(!current.exists||current.data().version!==version)throw new Error('Document version changed');
 if(previous.exists)return {kind,version,action,recorded:true};
 tx.create(record,{kind,version,action,recordedAt:Date.now()});
 return {kind,version,action,recorded:true};
 });
}
export async function legalAcknowledgementStatus(db,uid,{enabled=false}={}){
 if(!enabled||typeof uid!=='string'||!uid||uid.includes('/'))throw new Error('Disabled or invalid');
 return db.runTransaction(async tx=>{
 const result=[];
 for(const [kind,action] of Object.entries(actions)){
 const current=await tx.get(db.collection('legalPublished').doc(kind));
 if(!current.exists){result.push({kind,action,available:false,recorded:false});continue;}
 const version=current.data().version;
 const record=await tx.get(db.collection('legalAcknowledgements').doc(uid).collection('records').doc(kind+'_'+version));
 result.push({kind,action,available:true,version,recorded:record.exists});
 }
 return result;
 });
}
// Explicit consent and withdrawal require a separate reviewed lifecycle.
// No endpoint, collection access rule or production collection is enabled here.
