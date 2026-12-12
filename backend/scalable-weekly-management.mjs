const valid=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{1,128}$/.test(x);
function ref(db,id,uid){if(!valid(id)||!valid(uid))throw Error('Invalid request');return db.collection('weeklyGroupsV2').doc(id);}
export async function leaveV2(db,id,uid){
 const g=ref(db,id,uid),m=g.collection('members').doc(uid);
 return db.runTransaction(async tx=>{
 const [s,p]=await Promise.all([tx.get(g),tx.get(m)]);
 if(!s.exists||s.data().lifecycle==='archived'||s.data().schemaVersion!==2||s.data().owner===uid)throw Error('Forbidden');
 if(!p.exists||!p.data().active)return {left:true};
 tx.update(m,{active:false});
 tx.update(g,{memberCount:s.data().memberCount-1,closingCountersVerified:false,...(s.data().ownerOffer?.to===uid?{ownerOffer:null}:{})});
 return {left:true};
 });
}
export async function offerV2(db,id,uid,to,now=Date.now()){
 const g=ref(db,id,uid);
 if(!valid(to)||to===uid)throw Error('Invalid recipient');
 return db.runTransaction(async tx=>{
 const [s,m]=await Promise.all([tx.get(g),tx.get(g.collection('members').doc(to))]);
 if(!s.exists||s.data().lifecycle==='archived'||s.data().schemaVersion!==2||s.data().owner!==uid||!m.exists||m.data().active!==true)throw Error('Forbidden');
 tx.update(g,{ownerOffer:{from:uid,to,expiresAt:now+86400000}});
 return {offered:true};
 });
}
export async function respondOfferV2(db,id,uid,accept,now=Date.now()){
 const g=ref(db,id,uid);
 if(typeof accept!=='boolean')throw Error('Invalid response');
 return db.runTransaction(async tx=>{
 const [s,m]=await Promise.all([tx.get(g),tx.get(g.collection('members').doc(uid))]);
 if(!s.exists||s.data().lifecycle==='archived'||s.data().schemaVersion!==2||!m.exists||m.data().active!==true)throw Error('Forbidden');
 const o=s.data().ownerOffer;
 if(!o||o.to!==uid||o.from!==s.data().owner||o.expiresAt<=now)throw Error('Unavailable');
 tx.update(g,accept?{owner:uid,ownerOffer:null}:{ownerOffer:null});
 return {accepted:accept};
 });
}
