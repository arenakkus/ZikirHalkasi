import {readProgress} from './event-progress-view.mjs';
import {updateEvent} from './rotating-event-service.mjs';
export function eventHandler({db,auth,eligible,enabled=false}){
 return async(req,res)=>{
 res.set?.('Cache-Control','no-store');
 if(!enabled)return res.status(503).json({error:'Unavailable'});
 if(req.method!=='POST')return res.status(405).json({error:'Method not allowed'});
 try{
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'');
 if(!token)return res.status(401).json({error:'Unauthorized'});
 const user=await auth.verifyIdToken(token[1],true);
 if(!user.email_verified||typeof eligible!=='function'||!await eligible(user.uid))return res.status(403).json({error:'Forbidden'});
 const b=req.body||{};
 if(b.action==='read')return res.status(200).json(await readProgress(db,b.eventId,user.uid));
 if(b.action==='update')return res.status(200).json(await updateEvent(db,b.eventId,user.uid,b.command));
 return res.status(400).json({error:'Invalid action'});
 }catch{return res.status(400).json({error:'Request rejected'});}
 };
}
