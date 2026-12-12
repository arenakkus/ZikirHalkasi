import {setWeeklyDevice} from './weekly-notification-devices.mjs';
import {leaveWeeklyGroup,transferWeeklyOwner,respondOwnerOffer} from './weekly-membership.mjs';
import {createWeeklyGroup} from './weekly-group-create.mjs';
import {joinPublicWeekly,requestWeeklyMembership,inviteWeekly} from './weekly-invitations.mjs';
import {publicWeeklyDirectory} from './weekly-directory.mjs';
import {weeklyAdminView} from './weekly-admin-view.mjs';
import {weeklyMemberView} from './weekly-member-view.mjs';
import {weeklyStore} from './weekly-firestore-store.mjs';
export function weeklyHandler({db,auth,eligible,enabled=false,deviceRegistrationEnabled=false}){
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
 if(b?.command?.type==='notificationDevice'){
 try{
 return res.status(200).json(await setWeeklyDevice(db,user.uid,{token:b.command.token,enabled:b.command.enabled},{allowed:deviceRegistrationEnabled}));
 }catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(b?.command?.type==='myTasks'){
 try{
 const after=b.command.after??null;
 if(after!==null&&(typeof after!=='string'||!/^[A-Za-z0-9_-]{1,1000}$/.test(after)))throw Error('Invalid cursor');
 let q=db.collection('weeklyPersonalTasks').doc(user.uid).collection('tasks').orderBy('__name__');
 if(after!==null)q=q.startAfter(after);
 const page=await q.limit(30).get();
 return res.status(200).json({tasks:page.docs.map(d=>{const t=d.data();return {groupId:t.groupId,taskId:t.taskId,kind:t.kind,deadline:t.deadline,done:t.done,target:t.target};}),next:page.size===30?page.docs[29].id:null});
 }catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(b?.command?.type==='respondOwnerOffer'){
 try{return res.status(200).json(await respondOwnerOffer(db,b.groupId,user.uid,b.command.accept));}catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(b?.command?.type==='managementMembers'){
 try{
 if(typeof b.groupId!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(b.groupId))throw Error('Invalid group');
 const snap=await db.collection('weeklyCycles').doc(b.groupId).get();
 if(!snap.exists||snap.data().owner!==user.uid)throw Error('Forbidden');
 const ids=snap.data().memberIds;
 const offset=b.command.offset??0;
 if(!Number.isSafeInteger(offset)||offset<0)throw Error('Invalid offset');
 const members=ids.slice(offset,offset+30).map((id,i)=>({id,label:'Üye '+(offset+i+1),owner:id===user.uid}));
 return res.status(200).json({members,next:offset+30<ids.length?offset+30:null});
 }catch{return res.status(403).json({error:'Unavailable'});}
 }
 if(b?.command?.type==='transferOwner'){
 try{return res.status(200).json(await transferWeeklyOwner(db,b.groupId,user.uid,b.command.nextOwner));}catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(b?.command?.type==='leaveGroup'){
 try{return res.status(200).json(await leaveWeeklyGroup(db,b.groupId,user.uid));}catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(b?.command?.type==='myGroups'){
 try{
 const after=b.command.after??null;
 if(after!==null&&(typeof after!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(after)))throw Error('Invalid cursor');
 let q=db.collection('weeklyCycles').where('memberIds','array-contains',user.uid).orderBy('__name__');
 if(after!==null)q=q.startAfter(after);
 const page=await q.limit(30).get();
 return res.status(200).json({groups:page.docs.map(d=>{const g=d.data();return {id:d.id,name:g.name,kind:g.kind,private:g.private,owner:g.owner===user.uid,ownerOffer:g.ownerOffer?.to===user.uid&&g.ownerOffer?.from===g.owner&&g.ownerOffer?.expiresAt>Date.now()};}),next:page.size===30?page.docs[29].id:null});
 }catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(['createGroup','joinPublic','joinInvite','invite'].includes(b?.command?.type)){
 try{
 const cmd=b.command;
 const result=cmd.type==='createGroup'?await createWeeklyGroup(db,user.uid,cmd):cmd.type==='joinPublic'?await joinPublicWeekly(db,b.groupId,user.uid):cmd.type==='joinInvite'?await requestWeeklyMembership(db,user.uid,cmd.code):await inviteWeekly(db,b.groupId,user.uid);
 return res.status(200).json(result);
 }catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(b?.command?.type==='directory'){
 try{return res.status(200).json(await publicWeeklyDirectory(db,{after:b.command.after??null,limit:b.command.limit??30}));}catch{return res.status(400).json({error:'Request rejected'});}
 }
 if(['read','adminRead'].includes(b?.command?.type)){
 try{
 if(typeof b.groupId!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(b.groupId))throw Error('Invalid group');
 const snap=await db.collection('weeklyCycles').doc(b.groupId).get();
 if(!snap.exists)throw Error('Unavailable');
 return res.status(200).json(b.command.type==='adminRead'?weeklyAdminView(snap.data(),user.uid):weeklyMemberView(snap.data(),user.uid));
 }catch{return res.status(403).json({error:'Unavailable'});}
 }
 if(!b||!b.command||!['respond','claim','complete','prayer','zikrPrayer'].includes(b.command.type))return res.status(400).json({error:'Invalid command'});
 try{
 const result=await store.update(b.groupId,user.uid,b.operationId,b.command);
 return res.status(200).json(result);
 }catch{return res.status(400).json({error:'Request rejected'});}
 };
}
