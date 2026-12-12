const kinds=new Set(['deleteAccount','accessData','withdrawConsent']);
export async function requestPrivacyAction(db,uid,kind,{enabled=false}={}){
 if(!enabled||typeof uid!=='string'||!uid||uid.includes('/')||!kinds.has(kind))throw new Error('Invalid or disabled');
 const ref=db.collection('privacyRequests').doc(uid).collection('requests').doc(kind);
 return db.runTransaction(async tx=>{
 const existing=await tx.get(ref);
 if(existing.exists&&['pending','processing'].includes(existing.data().status))return {kind,status:existing.data().status};
 tx.set(ref,{kind,status:'pending',requestedAt:Date.now()});
 return {kind,status:'pending'};
 });
}
export function privacyRequestHandler({db,auth,enabled=false}){
 return async(req,res)=>{
 res.set('Cache-Control','no-store');
 if(!enabled)return res.status(503).json({error:'Disabled'});
 if(req.method!=='POST')return res.status(405).json({error:'Method'});
 let user;
 try{
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'')?.[1];
 if(!token)throw new Error();
 user=await auth.verifyIdToken(token,true);
 }catch{return res.status(401).json({error:'Unauthorized'});}
 try{
 const {kind,action}=req.body||{};
 if(!kinds.has(kind))return res.status(400).json({error:'Invalid kind'});
 if(action==='status'){
 const doc=await db.collection('privacyRequests').doc(user.uid).collection('requests').doc(kind).get();
 return res.json({kind,status:doc.exists?doc.data().status:'none'});
 }
 if(action!=='request')return res.status(400).json({error:'Invalid action'});
 if(kind==='deleteAccount'&&(!Number.isFinite(user.auth_time)||Date.now()/1000-user.auth_time>300))return res.status(403).json({error:'Recent authentication required'});
 return res.json(await requestPrivacyAction(db,user.uid,kind,{enabled}));
 }catch{return res.status(409).json({error:'Operation rejected'});}
 };
}
// This queues requests only. A reviewed deletion/export worker and access revocation
// must be implemented before enabling. No completion is claimed here.
