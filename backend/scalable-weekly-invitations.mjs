import {randomBytes,createHash} from 'node:crypto';
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
const hash=x=>createHash('sha256').update(x).digest('hex');
export async function inviteScalableMember(db,groupId,actor,now=Date.now()){
 if(!valid(groupId)||!valid(actor))throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const code=randomBytes(24).toString('base64url');
 const ref=db.collection('weeklyInvitesV2').doc(hash(code));
 await db.runTransaction(async tx=>{
 const g=await tx.get(group);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2||g.data().private!==true||g.data().owner!==actor)throw Error('Forbidden');
 tx.create(ref,{groupId,issuer:actor,expiresAt:now+86400000});
 });
 return {code};
}
export async function redeemScalableInvite(db,uid,code,now=Date.now()){
 if(!valid(uid)||typeof code!=='string'||!/^[A-Za-z0-9_-]{32}$/.test(code))throw Error('Invalid request');
 const ref=db.collection('weeklyInvitesV2').doc(hash(code));
 return db.runTransaction(async tx=>{
 const invite=await tx.get(ref);
 if(!invite.exists||invite.data().expiresAt<=now)throw Error('Unavailable');
 const v=invite.data();
 const group=db.collection('weeklyGroupsV2').doc(v.groupId);
 const member=group.collection('members').doc(uid);
 const [g,m]=await Promise.all([tx.get(group),tx.get(member)]);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().schemaVersion!==2||g.data().private!==true||g.data().owner!==v.issuer||m.exists)throw Error('Unavailable');
 const s=g.data(),order=s.nextOrder;
 if(!Number.isSafeInteger(order)||order<1||order>=Number.MAX_SAFE_INTEGER)throw Error('Invalid order');
 tx.create(member,{uid,order,joinedAt:now,active:true});
 tx.create(group.collection('intentions').doc(String(order)),{uid,order,target:s.target,total:0,completedCount:0,prayerRecorded:false});
 tx.update(group,{closingCountersVerified:false,nextOrder:order+1,memberCount:s.memberCount+1});
 tx.delete(ref);
 return {joined:true,groupId:v.groupId};
 });
}
