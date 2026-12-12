import {saveMediaSettings} from './media-admin.mjs';
// Transport adapter: inject Firebase Admin SDK dependencies at deployment.
export function createAdminHandler({auth,db,serverTimestamp}) {
 return async (authorization,body)=>{
  if(typeof authorization!=='string'||!authorization.startsWith('Bearer '))return {status:401};
  let actor;
  try {actor=await auth.verifyIdToken(authorization.slice(7),true);} catch {return {status:401};}
  if(actor.admin!==true||actor.email_verified!==true)return {status:403};
  if(!body||typeof body!=='object'||Array.isArray(body))return {status:400};
  try {await saveMediaSettings(db,actor,body,serverTimestamp);return {status:200};}
  catch(e){return {status:e.message==='Invalid settings'||e.message==='Invalid limit'?400:500};}
 };
}
