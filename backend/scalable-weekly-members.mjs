// Separate storage version; not yet connected to the legacy weekly engine.
const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
export async function joinScalablePublic(db,groupId,uid,now=Date.now()){
 if(!valid(groupId)||!valid(uid))throw Error('Invalid identifier');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const member=group.collection('members').doc(uid);
 return db.runTransaction(async tx=>{
 const g=await tx.get(group),m=await tx.get(member);
 if(!g.exists||g.data().lifecycle==='archived'||g.data().private!==false||g.data().schemaVersion!==2)throw Error('Unavailable');
 if(m.exists)return {joined:true};
 const order=g.data().nextOrder;
 if(!Number.isSafeInteger(order)||order<1||order>=Number.MAX_SAFE_INTEGER)throw Error('Invalid order');
 tx.create(member,{uid,order,joinedAt:now,active:true});
 tx.create(group.collection('intentions').doc(String(order)),{uid,order,target:g.data().target,total:0,completedCount:0,prayerRecorded:false});
 tx.update(group,{closingCountersVerified:false,nextOrder:order+1,memberCount:g.data().memberCount+1});
 return {joined:true};
 });
}
export async function listScalableMembers(db,groupId,actor,after=0,limit=50){
 if(!valid(groupId)||!valid(actor)||!Number.isSafeInteger(after)||after<0||!Number.isInteger(limit)||limit<1||limit>100)throw Error('Invalid request');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const g=await group.get();
 if(!g.exists||g.data().lifecycle==='archived'||g.data().owner!==actor)throw Error('Forbidden');
 const page=await group.collection('members').orderBy('order').startAfter(after).limit(limit).get();
 return {members:page.docs.map(d=>({uid:d.id,order:d.data().order,active:d.data().active})),next:page.size===limit?page.docs[page.size-1].data().order:null};
}
