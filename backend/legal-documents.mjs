// Trusted server only. Drafts never become public automatically.
export const legalKinds=Object.freeze(['kvkk','religiousData','privacy','terms','consent','retention','community']);
function validate(kind,body){
 if(!legalKinds.includes(kind)||typeof body!=='string'||!body.trim()||body.length>60000)throw new Error('Invalid document');
}
export async function saveLegalDraft(db,{kind,body,actor},{enabled=false}={}){
 if(!enabled||!actor)throw new Error('Disabled');
 validate(kind,body);
 await db.collection('legalDrafts').doc(kind).set({body,actor,updatedAt:Date.now()});
}
export async function publishLegalDraft(db,{kind,actor,expectedUpdatedAt,reviewApproved},{enabled=false}={}){
 if(!enabled||!actor||reviewApproved!==true)throw new Error('Disabled or unreviewed');
 if(!legalKinds.includes(kind))throw new Error('Invalid kind');
 const draft=db.collection('legalDrafts').doc(kind);
 const current=db.collection('legalPublished').doc(kind);
 return db.runTransaction(async tx=>{
 const d=await tx.get(draft),c=await tx.get(current);
 if(!d.exists||d.data().updatedAt!==expectedUpdatedAt)throw new Error('Draft changed');
 const body=d.data().body;
 validate(kind,body);
 if(/\[[^\]]+\]|YAYIN İÇİN ONAYLANMAMIŞTIR/i.test(body))throw new Error('Unresolved draft');
 const version=(c.exists?c.data().version:0)+1;
 const published={kind,body,version,publishedAt:Date.now()};
 tx.create(current.collection('versions').doc(String(version)),{...published,actor});
 tx.set(current,published);
 return {kind,version};
 });
}
// Callers must verify admin custom claim and eligibility before invoking these functions.
// No public endpoint or production consent collection is enabled by this module.
