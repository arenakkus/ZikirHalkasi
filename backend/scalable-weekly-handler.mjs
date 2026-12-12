import {leaveV2,offerV2,respondOfferV2} from './scalable-weekly-management.mjs';
import {scalableDirectory,scalableMyTasks,scalableMyGroups,scalableGroupView} from './scalable-weekly-views.mjs';
import {createScalableGroup} from './scalable-weekly-create.mjs';
import {joinScalablePublic,listScalableMembers} from './scalable-weekly-members.mjs';
import {inviteScalableMember,redeemScalableInvite} from './scalable-weekly-invitations.mjs';
import {respondScalableWeek} from './scalable-weekly-participation.mjs';
import {claimScalableCuz,completeScalableCuz} from './scalable-weekly-tasks.mjs';
import {claimScalableZikr,completeScalableZikr} from './scalable-weekly-zikr.mjs';
import {recordScalablePrayer} from './scalable-weekly-prayers.mjs';
export function scalableWeeklyHandler({db,auth,eligible,enabled=false}){
 return async(req,res)=>{
 res.set?.('Cache-Control','no-store');
 if(!enabled)return res.status(503).json({error:'Unavailable'});
 if(req.method!=='POST')return res.status(405).json({error:'Method not allowed'});
 const token=/^Bearer (\S+)$/.exec(req.headers.authorization||'');
 if(!token)return res.status(401).json({error:'Unauthorized'});
 let user;
 try{user=await auth.verifyIdToken(token[1],true);}catch{return res.status(401).json({error:'Unauthorized'});}
 try{
 if(!user.email_verified||typeof eligible!=='function'||!await eligible(user.uid))return res.status(403).json({error:'Forbidden'});
 const {groupId,operationId,command:c}=req.body;
 const uid=user.uid;
 let result;
 switch(c.type){
 case 'managementMembers':{
 const p=await listScalableMembers(db,groupId,uid,c.offset??0,30);
 result={members:p.members.filter(m=>m.active).map(m=>({id:m.uid,label:'Üye '+m.order,owner:m.uid===uid})),next:p.next};break;
 }
 case 'leaveGroup':result=await leaveV2(db,groupId,uid);break;
 case 'transferOwner':result=await offerV2(db,groupId,uid,c.nextOwner);break;
 case 'respondOwnerOffer':result=await respondOfferV2(db,groupId,uid,c.accept);break;
 case 'myGroups':result=await scalableMyGroups(db,uid,c.after??null);break;
 case 'read':result=await scalableGroupView(db,groupId,uid);break;
 case 'adminRead':result=await scalableGroupView(db,groupId,uid,true);break;
 case 'directory':result=await scalableDirectory(db,c.after);break;
 case 'myTasks':result=await scalableMyTasks(db,uid,c.after);break;
 case 'createGroup':result=await createScalableGroup(db,uid,c);break;
 case 'joinPublic':result=await joinScalablePublic(db,groupId,uid);break;
 case 'joinInvite':result=await redeemScalableInvite(db,uid,c.code);break;
 case 'invite':result=await inviteScalableMember(db,groupId,uid);break;
 case 'respond':result=await respondScalableWeek(db,{groupId,uid,weekId:c.weekId,accept:c.accept});break;
 case 'claimCuz':result=await claimScalableCuz(db,{groupId,uid,weekId:c.weekId,intentionId:c.intentionId,cuz:c.cuz});break;
 case 'completeCuz':result=await completeScalableCuz(db,{groupId,uid,intentionId:c.intentionId,cuz:c.cuz});break;
 case 'claimZikr':result=await claimScalableZikr(db,{groupId,uid,weekId:c.weekId,taskId:c.taskId,amount:c.amount});break;
 case 'completeZikr':result=await completeScalableZikr(db,{groupId,uid,taskId:c.taskId,operationId,amount:c.amount});break;
 case 'prayer':result=await recordScalablePrayer(db,{groupId,actor:uid,intentionId:c.intentionId});break;
 default:return res.status(400).json({error:'Invalid command'});
 }
 return res.status(200).json(result);
 }catch{return res.status(400).json({error:'Request rejected'});}
 };
}
