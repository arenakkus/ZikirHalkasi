import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createAdminHandler} from './admin-handler.mjs';
test('reject missing, invalid and non-admin tokens',async()=>{
 const handler=createAdminHandler({auth:{verifyIdToken:async(token,revoked)=>{assert.equal(revoked,true);if(token==='bad')throw Error();return {uid:'u',admin:false,email_verified:true};}}});
 assert.equal((await handler(null,{})).status,401);
 assert.equal((await handler('Bearer bad',{})).status,401);
 assert.equal((await handler('Bearer user',{})).status,403);
});
