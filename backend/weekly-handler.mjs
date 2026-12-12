import {weeklyStore} from './weekly-firestore-store.mjs';
export function weeklyHandler({db,auth,eligible,enabled=false}){
 const store=weeklyStore(db,{enabled});
 return async(req,res)=>{
 res.set?.('Cache-Control','no-store');
 if(!enabled)return res.status(503).json({error:'Unavailable'});
 if(req.method!=='POST')return res.status(405).json({error:'Method not allowed'});
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'');
 if(!token)return res.status(401).json({error:'Unauthorized'});
 let user;
 try{user=await auth.verifyIdToken(token[1],true);}catch{return res.status(401).json({error:'Unauthorized'});}
 if(!user.email_verified||typeof eligible!=='function'||!await eligible(user.uid))return res.status(403).json({error:'Forbidden'});
 const b=req.body;
 if(!b||!b.command||!['respond','claim','complete','prayer','zikrPrayer'].includes(b.command.type))return res.status(400).json({error:'Invalid command'});
 try{
 const result=await store.update(b.groupId,user.uid,b.operationId,b.command);
 return res.status(200).json(result);
 }catch{return res.status(400).json({error:'Request rejected'});}
 };
}
