import {rolloverScalableWeek} from './scalable-weekly-rollover.mjs';
export async function runScalableScheduler(db,{enabled=false,after=null,limit=30,now=Date.now()}={}){
 if(!enabled||!Number.isInteger(limit)||limit<1||limit>100||!Number.isSafeInteger(now)||(after!==null&&(typeof after!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(after))))throw Error('Unavailable');
 let query=db.collection('weeklyGroupsV2').orderBy('__name__');
 if(after!==null)query=query.startAfter(after);
 const page=await query.limit(limit).get();
 const results=[];
 for(const doc of page.docs){
 try{
 const result=await rolloverScalableWeek(db,doc.id,{enabled:true,now});
 results.push({groupId:doc.id,status:result.status});
 }catch{
 results.push({groupId:doc.id,status:'retry'});
 }
 }
 return {results,next:page.size===limit?page.docs[page.size-1].id:null};
}
