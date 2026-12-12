import {test} from 'node:test';
import assert from 'node:assert/strict';
import {cleanupExpiredStatuses} from './media-cleanup.mjs';
test('cleanup only deletes matching status objects and retains failed records',async()=>{
 const deleted=[], records=[];
 const docs=['a','b','c'].map(id=>({id,data:()=>({storagePath:id==='b'?'profiles/b':'statusMedia/'+id}),ref:{delete:async()=>records.push(id)}}));
 const query={where:()=>query,orderBy:()=>query,limit:n=>{assert.equal(n,100);return query;},get:async()=>({docs})};
 const db={collection:()=>query};
 const bucket={file:path=>({delete:async()=>{if(path==='statusMedia/c')throw Error('temporary');deleted.push(path);}})};
 assert.deepEqual(await cleanupExpiredStatuses(db,bucket),{removed:1,failed:2});
 assert.deepEqual(deleted,['statusMedia/a']);
 assert.deepEqual(records,['a']);
});
