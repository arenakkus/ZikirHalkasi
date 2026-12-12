import {randomBytes,createHash} from 'node:crypto';
const hash=s=>createHash('sha256').update(s).digest('hex');
const valid=s=>typeof s==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(s);
// Test only. Trusted transport must verify identity and eligibility.
export async function inviteMember(db,groupId,uid){
 if(!valid(groupId)||!valid(uid))throw Error('Invalid input');
 const group=db.collection('groups').doc(groupId);
 const code=randomBytes(24).toString('base64url');
 await db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().owner!==uid||g.data().activeEvent||g.data().memberIds.length>=20)throw Error('Forbidden');
 tx.create(db.collection('groupInvites').doc(hash(code)),{groupId,expiresAt:Date.now()+86400000,used:false});
 });
 return {code};
}
export async function requestMembership(db,uid,code){
 if(!valid(uid)||typeof code!=='string'||!/^[A-Za-z0-9_-]{32}$/.test(code))throw Error('Invalid input');
 const invite=db.collection('groupInvites').doc(hash(code));
 return db.runTransaction(async tx=>{
 const i=await tx.get(invite);
 if(!i.exists||i.data().used||i.data().expiresAt<=Date.now())throw Error('Invalid invitation');
 const group=db.collection('groups').doc(i.data().groupId);
 const req=group.collection('requests').doc(uid);
 const g=await tx.get(group),r=await tx.get(req);
 if(!g.exists||g.data().activeEvent||g.data().memberIds.includes(uid)||g.data().memberIds.length>=20||r.exists)throw Error('Cannot join');
 tx.create(req,{status:'pending'});
 tx.update(invite,{used:true});
 return {groupId:group.id,status:'pending'};
 });
}
export async function decideMembership(db,groupId,owner,uid,approve){
 if(![groupId,owner,uid].every(valid)||typeof approve!=='boolean')throw Error('Invalid input');
 const group=db.collection('groups').doc(groupId),req=group.collection('requests').doc(uid);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group),r=await tx.get(req);
 if(!g.exists||g.data().owner!==owner||!r.exists||r.data().status!=='pending')throw Error('Forbidden');
 if(approve){
 const ids=g.data().memberIds;
 if(g.data().activeEvent||ids.length>=20||ids.includes(uid))throw Error('Cannot join');
 tx.update(group,{memberIds:[...ids,uid]});
 }
 tx.delete(req);
 return {approved:approve};
 });
}
