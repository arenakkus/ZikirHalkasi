import {randomBytes,createHash} from 'node:crypto';
const hash=s=>createHash('sha256').update(s).digest('hex');
const valid=s=>typeof s==='string'&&/^[a-zA-Z0-9_-]{1,128}$/.test(s);
// Test domain only. Future transport must verify identity and eligibility.
export async function createCircle(db,uid,target){
 if(!valid(uid)||!Number.isSafeInteger(target)||target<1||target>1000000)throw Error('Invalid input');
 const circle=db.collection('circles').doc();
 const code=randomBytes(24).toString('base64url');
 const invite=db.collection('circleInvites').doc(hash(code));
 await db.runTransaction(async tx=>{
 tx.create(circle,{owner:uid,target,total:0,status:'active',memberCount:1});
 tx.create(circle.collection('members').doc(uid),{active:true,contribution:0});
 tx.create(invite,{circleId:circle.id,expiresAt:Date.now()+86400000,used:false});
 });
 return {circleId:circle.id,code};
}
export async function joinCircle(db,uid,code){
 if(!valid(uid)||typeof code!=='string'||!/^[A-Za-z0-9_-]{32}$/.test(code))throw Error('Invalid input');
 const invite=db.collection('circleInvites').doc(hash(code));
 return db.runTransaction(async tx=>{
 const i=await tx.get(invite);
 if(!i.exists||i.data().used||i.data().expiresAt<=Date.now())throw Error('Invalid invitation');
 const circle=db.collection('circles').doc(i.data().circleId);
 const member=circle.collection('members').doc(uid);
 const c=await tx.get(circle),m=await tx.get(member);
 if(!c.exists||c.data().status!=='active'||c.data().memberCount>=20||m.exists)throw Error('Cannot join');
 tx.create(member,{active:true,contribution:0});
 tx.update(circle,{memberCount:c.data().memberCount+1});
 tx.update(invite,{used:true});
 return {circleId:circle.id};
 });
}
