import {test} from 'node:test';
import assert from 'node:assert/strict';
import {addZikr} from './circle-counter.mjs';
test('target cap, duplicate request and membership',async()=>{
 const data=new Map([['circles/c',{total:95,target:100,status:'active'}],['circles/c/members/u',{active:true}]]);
 const ref=p=>({path:p,collection:n=>({doc:id=>ref(p+'/'+n+'/'+id)})});
 const db={collection:n=>({doc:id=>ref(n+'/'+id)}),runTransaction:async fn=>fn({get:async r=>({exists:data.has(r.path),data:()=>data.get(r.path)}),update:(r,v)=>data.set(r.path,{...data.get(r.path),...v}),set:(r,v)=>data.set(r.path,v)})};
 const result=await addZikr(db,'c','u',10,'op1');
 assert.deepEqual(result,{accepted:5,total:100,completed:true});
 assert.deepEqual(await addZikr(db,'c','u',10,'op1'),result);
 await assert.rejects(addZikr(db,'c','other',1,'op2'));
 await assert.rejects(addZikr(db,'c','u',1,'op3'));
});
