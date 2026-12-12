import {createHash} from 'node:crypto';
export async function setWeeklyDevice(db,uid,{token,enabled},{allowed=false}={}){
 if(!allowed||typeof uid!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(uid)||typeof enabled!=='boolean'||typeof token!=='string'||token.length<20||token.length>4096||/\s/.test(token))throw Error('Invalid request');
 const key=createHash('sha256').update(token).digest('hex');
 const binding=db.collection('weeklyDeviceBindings').doc(key);
 const ref=db.collection('weeklyNotificationDevices').doc(uid).collection('devices').doc(key);
 return db.runTransaction(async tx=>{
 const previous=await tx.get(binding);
 const owner=previous.exists?previous.data().uid:null;
 if(enabled){
 if(owner&&owner!==uid)throw Error('Device already bound');
 tx.set(binding,{uid});
 tx.set(ref,{token,enabled:true,updatedAt:Date.now()});
 }else{
 if(owner===uid)tx.delete(binding);
 tx.delete(ref);
 }
 return {enabled};
 });
}
