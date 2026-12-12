import {randomBytes,createHash} from 'node:crypto';
const hash=code=>createHash('sha256').update(code).digest('hex');
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function inviteWeekly(db,groupId,actor,now=Date.now()){
 if(!valid(groupId)||!valid(actor))throw Error('Invalid request');
 const group=db.collection('weeklyCycles').doc(groupId);
 const code=randomBytes(24).toString('base64url');
 const invite=db.collection('weeklyInvitations').doc(hash(code));
 await db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().owner!==actor||g.data().memberIds.length>=20)throw Error('Forbidden');
 tx.create(invite,{groupId,expiresAt:now+86400000});
 });
 return {code};
}
export async function requestWeeklyMembership(db,uid,code,now=Date.now()){
 if(!valid(uid)||typeof code!=='string'||!/^[A-Za-z0-9_-]{32}$/.test(code))throw Error('Invalid request');
 const invite=db.collection('weeklyInvitations').doc(hash(code));
 return db.runTransaction(async tx=>{
 const i=await tx.get(invite);
 if(!i.exists||i.data().expiresAt<=now)throw Error('Invalid invitation');
 const group=db.collection('weeklyCycles').doc(i.data().groupId);
 const request=group.collection('requests').doc(uid);
 const g=await tx.get(group),r=await tx.get(request);
 if(!g.exists||g.data().memberIds.includes(uid)||g.data().memberIds.length>=20||r.exists)throw Error('Unavailable');
 tx.create(request,{uid,requestedAt:now});
 tx.delete(invite);
 return {pending:true};
 });
}
