import test from 'node:test';
import assert from 'node:assert/strict';
import {deleteAuthIdentity} from './privacy-auth-deletion.mjs';
const missing=()=>Object.assign(new Error('Missing'),{code:'auth/user-not-found'});
test('disabled adapter cannot access auth',async()=>{
 await assert.rejects(deleteAuthIdentity(null,'uid'),/blocked/);
});
test('deletion requires prior verification',async()=>{
 await assert.rejects(deleteAuthIdentity(null,'uid',{enabled:true}),/blocked/);
});
test('already deleted identity is safe to retry',async()=>{
 const auth={deleteUser:async()=>{throw missing()},getUser:async()=>{throw missing()}};
 assert.deepEqual(await deleteAuthIdentity(auth,'uid',{enabled:true,priorStagesVerified:true}),{verified:true});
});
test('existing identity cannot be reported deleted',async()=>{
 const auth={deleteUser:async()=>{},getUser:async()=>({uid:'uid'})};
 assert.deepEqual(await deleteAuthIdentity(auth,'uid',{enabled:true,priorStagesVerified:true}),{verified:false});
});
