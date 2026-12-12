import {inviteMember,requestMembership,decideMembership} from './group-invitations.mjs';
// Deployment adapter only. Eligibility and moderation must be supplied by trusted server.
export function groupHandler({db,auth,eligible,enabled=false}){
 return async (req,res)=>{
 if(!enabled)return res.status(503).json({error:'Unavailable'});
 if(req.method!=='POST')return res.status(405).json({error:'Method not allowed'});
 try{
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'');
 if(!token)return res.status(401).json({error:'Unauthorized'});
 const user=await auth.verifyIdToken(token[1],true);
 if(!user.email_verified||typeof eligible!=='function'||!await eligible(user.uid))return res.status(403).json({error:'Forbidden'});
 const b=req.body||{};
 let result;
 if(b.action==='invite')result=await inviteMember(db,b.groupId,user.uid);
 else if(b.action==='join')result=await requestMembership(db,user.uid,b.code);
 else if(b.action==='decide'){
 if(b.approve===true&&!await eligible(b.memberId))return res.status(403).json({error:'Forbidden'});
 result=await decideMembership(db,b.groupId,user.uid,b.memberId,b.approve);
 }else return res.status(400).json({error:'Invalid action'});
 return res.status(200).json(result);
 }catch{return res.status(400).json({error:'Request rejected'});}
 };
}
