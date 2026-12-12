// Trusted deletion worker only; not a complete anonymization adapter.
export async function cleanMembership(db,{uid,groupId},{enabled=false,revoked=false}={}){
 const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
 if(!enabled||revoked!==true||![uid,groupId].every(valid))throw Error('Blocked');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const member=group.collection('members').doc(uid);
 return db.runTransaction(async tx=>{
 const [g,m]=await Promise.all([tx.get(group),tx.get(member)]);
 if(!g.exists||g.data().schemaVersion!==2)throw Error('Invalid group');
 const d=g.data();
 // Ownerless groups must first be frozen by all write handlers.
 // Until that integration exists, do not remove the owner reference.
 if(d.owner===uid)return {verified:false,requiresOwnershipResolution:true};
 const changes={};
 if(d.ownerOffer?.to===uid||d.ownerOffer?.from===uid)changes.ownerOffer=null;
 if(m.exists){
 if(m.data().active===true){
 if(!Number.isSafeInteger(d.memberCount)||d.memberCount<1)throw Error('Invalid member count');
 changes.memberCount=d.memberCount-1;
 }
 tx.delete(member);
 changes.closingCountersVerified=false;
 }
 if(Object.keys(changes).length)tx.update(group,changes);
 return {verified:true};
 });
}
