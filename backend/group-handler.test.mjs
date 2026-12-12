import {test} from 'node:test';
import assert from 'node:assert/strict';
import {groupHandler} from './group-handler.mjs';
function response(){return {code:0,status(n){this.code=n;return this;},json(v){this.body=v;return this;}};}
test('membership disabled by default',async()=>{const r=response();await groupHandler({})({},r);assert.equal(r.code,503);});
test('membership requires authenticated verified eligible user',async()=>{
 const auth={verifyIdToken:async()=>({uid:'a',email_verified:true})};
 const handler=groupHandler({auth,enabled:true,eligible:async()=>false});
 const r=response();await handler({method:'POST',headers:{}},r);assert.equal(r.code,401);
 const s=response();await handler({method:'POST',headers:{authorization:'Bearer test'}},s);assert.equal(s.code,403);
});
