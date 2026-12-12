// Trusted server adapter. Only callable after all prior deletion stages
// have been verified by the worker; never expose as a public endpoint.
export async function deleteAuthIdentity(auth,uid,{enabled=false,priorStagesVerified=false}={}){
 if(!enabled||priorStagesVerified!==true||typeof uid!=='string'||!uid||uid.includes('/'))throw Error('Deletion blocked');
 try{await auth.deleteUser(uid);}
 catch(error){if(error?.code!=='auth/user-not-found')throw error;}
 try{await auth.getUser(uid);return {verified:false};}
 catch(error){if(error?.code==='auth/user-not-found')return {verified:true};throw error;}
}
