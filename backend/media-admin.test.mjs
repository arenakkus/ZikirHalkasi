import {test} from 'node:test';
import assert from 'node:assert/strict';
import {saveMediaSettings} from './media-admin.mjs';
const settings={photosEnabled:false,videosEnabled:false,downloadsEnabled:false,photoMaxBytes:307200,videoMaxBytes:2097152,videoMaxSeconds:15,dailyLimit:0};
const actor={uid:'test-admin',admin:true,email_verified:true};
test('reject unauthorized and invalid settings',async()=>{
 await assert.rejects(saveMediaSettings(null,{...actor,admin:false},settings,()=>0));
 await assert.rejects(saveMediaSettings(null,actor,{...settings,dailyLimit:21},()=>0));
});
test('settings and audit written in same transaction',async()=>{
 const writes=[];
 const db={collection:name=>({doc:id=>name+'/'+(id??'audit-id')}),runTransaction:async fn=>fn({get:async()=>({data:()=>({...settings,dailyLimit:5})}),set:(ref,data)=>writes.push({ref,data})})};
 await saveMediaSettings(db,actor,settings,()=>123);
 assert.equal(writes.length,2);
 assert.equal(writes[0].ref,'settings/media');
 assert.equal(writes[1].data.actorUid,actor.uid);
 assert.equal(writes[1].data.before.dailyLimit,5);
 assert.equal(writes[1].data.after.dailyLimit,0);
});
