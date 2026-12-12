import {legalKinds} from './legal-documents.mjs';
import {recordLegalAcknowledgement,legalAcknowledgementStatus} from './legal-acknowledgements.mjs';
export function legalUserHandler({db,auth,eligible,enabled=false}){
 return async(req,res)=>{
 res.set('Cache-Control','no-store');
 if(!enabled)return res.status(503).json({error:'Disabled'});
 if(req.method!=='POST')return res.status(405).json({error:'Method'});
 const {action,kind,version,acknowledgement}=req.body||{};
 try{
 if(action==='document'){
 if(!legalKinds.includes(kind))return res.status(400).json({error:'Invalid kind'});
 const doc=await db.collection('legalPublished').doc(kind).get();
 if(!doc.exists)return res.status(404).json({error:'Unavailable'});
 const d=doc.data();
 return res.json({kind,body:d.body,version:d.version,publishedAt:d.publishedAt});
 }
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'')?.[1];
 if(!token)return res.status(401).json({error:'Unauthorized'});
 const user=await auth.verifyIdToken(token,true);
 if(user.email_verified!==true||typeof eligible!=='function'||!await eligible(user.uid))return res.status(403).json({error:'Forbidden'});
 if(action==='status')return res.json({documents:await legalAcknowledgementStatus(db,user.uid,{enabled})});
 if(action==='acknowledge')return res.json(await recordLegalAcknowledgement(db,{uid:user.uid,kind,version,action:acknowledgement},{enabled}));
 return res.status(400).json({error:'Invalid action'});
 }catch{return res.status(409).json({error:'Operation rejected'});}
 };
}
