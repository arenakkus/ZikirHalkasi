export async function publicWeeklyDirectory(db,{after=null,limit=30}={}){
 if(!Number.isInteger(limit)||limit<1||limit>50||after!==null&&(typeof after!=='string'||!/^[A-Za-z0-9_-]{1,128}$/.test(after)))throw Error('Invalid page');
 let query=db.collection('weeklyCycles').where('private','==',false).orderBy('__name__');
 if(after!==null)query=query.startAfter(after);
 const page=await query.limit(limit).get();
 return {groups:page.docs.map(d=>{const g=d.data();return {id:d.id,name:g.name,kind:g.kind,target:g.target,memberCount:g.memberIds.length};}),next:page.size===limit?page.docs[page.size-1].id:null};
}
