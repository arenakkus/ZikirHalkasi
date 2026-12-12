import {weeklyStore} from './weekly-firestore-store.mjs';
import {enqueueFridayReminders} from './weekly-reminder-outbox.mjs';
// Invoke only from a trusted scheduler; disabled until deployment review.
export async function runWeeklyScheduler(db,{enabled=false,after=null,limit=30,now=Date.now()}={}){
 if(!enabled)throw Error('Unavailable');
 if(!Number.isSafeInteger(limit)||limit<1||limit>100)throw Error('Invalid limit');
 if(after!==null&&(typeof after!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(after)))throw Error('Invalid cursor');
 let q=db.collection('weeklyCycles').orderBy('__name__');
 if(after!==null)q=q.startAfter(after);
 const page=await q.limit(limit).get();
 const store=weeklyStore(db,{enabled:true});
 const results=[];
 for(const doc of page.docs){
 try{
 const week=doc.data().week;
 if(now>=week.endsAt)results.push({id:doc.id,status:await store.rollover(doc.id)});
 else if(now>=week.reviewAt)results.push({id:doc.id,status:'review',queued:await enqueueFridayReminders(db,doc.id,now)});
 else results.push({id:doc.id,status:'active'});
 }catch{results.push({id:doc.id,status:'retry'});}
 }
 return {results,next:page.size===limit?page.docs[page.size-1].id:null};
}
