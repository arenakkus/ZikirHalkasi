import {changeCuz,progress} from './hatim-policy.mjs';
// Private test service. Verified identity required at transport boundary.
export async function updateHatim(db,id,uid,number,action){
 for(const v of [id,uid])if(typeof v!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(v))throw Error('Invalid identifier');
 const ref=db.collection('hatims').doc(id);
 const member=ref.collection('members').doc(uid);
 return db.runTransaction(async tx=>{
 const h=await tx.get(ref),m=await tx.get(member);
 if(!h.exists||!m.exists||m.data().active!==true)throw Error('Forbidden');
 const cuz=changeCuz(h.data().cuz,number,uid,action);
 const result=progress(cuz);
 tx.update(ref,{cuz,...result});
 return result;
 });
}
