// Trusted worker only. Activation requires transactional closure guards
// in every group writer, scheduler, invitation redemption and directory query.
export async function archiveOwnerlessGroup(db,{uid,groupId},{enabled=false,revoked=false,closureGuardsVerified=false}={}){
 const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
 if(!enabled||revoked!==true||closureGuardsVerified!==true||![uid,groupId].every(valid))throw Error('Blocked');
 const group=db.collection('weeklyGroupsV2').doc(groupId);
 const member=group.collection('members').doc(uid);
 return db.runTransaction(async tx=>{
 const [g,m]=await Promise.all([tx.get(group),tx.get(member)]);
 if(!g.exists||g.data().schemaVersion!==2)throw Error('Invalid group');
 const d=g.data();
 if(d.owner!==uid)return {verified:true,archived:d.lifecycle==='archived'};
 if(!Number.isSafeInteger(d.memberCount)||d.memberCount<0||(m.exists&&m.data().active===true&&d.memberCount<1))throw Error('Invalid member count');
 tx.update(group,{owner:null,ownerOffer:null,private:true,lifecycle:'archived',archivedAt:Date.now(),memberCount:d.memberCount-(m.exists&&m.data().active===true?1:0),closingCountersVerified:false});
 if(m.exists)tx.delete(member);
 return {verified:true,archived:true};
 });
}
// Does not remove historical identity references or cancel outstanding tasks.
// Do not enable until all closure guards and archival retention are verified.
