import {legalKinds,saveLegalDraft,publishLegalDraft} from './legal-documents.mjs';
export function legalAdminHandler({db,auth,enabled=false}){
 return async (req,res)=>{
 res.set('Cache-Control','no-store');
 if(!enabled)return res.status(503).json({error:'Disabled'});
 if(req.method!=='POST')return res.status(405).json({error:'Method'});
 let user;
 try{
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'')?.[1];
 if(!token)throw new Error();
 user=await auth.verifyIdToken(token,true);
 if(user.admin!==true||user.email_verified!==true)throw new Error();
 }catch{return res.status(403).json({error:'Forbidden'});}
 const {action,kind,body,expectedUpdatedAt,reviewApproved}=req.body||{};
 if(!legalKinds.includes(kind))return res.status(400).json({error:'Invalid kind'});
 try{
 if(action==='read'){
 const [draft,published]=await Promise.all([db.collection('legalDrafts').doc(kind).get(),db.collection('legalPublished').doc(kind).get()]);
 return res.json({draft:draft.data()??null,published:published.data()??null});
 }
 if(action==='save'){
 await saveLegalDraft(db,{kind,body,actor:user.uid},{enabled});
 return res.json({ok:true});
 }
 if(action==='publish'){
 return res.json(await publishLegalDraft(db,{kind,actor:user.uid,expectedUpdatedAt,reviewApproved},{enabled}));
 }
 return res.status(400).json({error:'Invalid action'});
 }catch{return res.status(409).json({error:'Operation rejected'});}
 };
}
