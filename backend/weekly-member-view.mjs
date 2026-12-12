// Return only the requesting member's tasks and aggregate group progress.
export function weeklyMemberView(state,uid){
 if(!state.memberIds.includes(uid))throw Error('Forbidden');
 const member=state.week.members.find(m=>m.uid===uid);
 const tasks=state.tasks.filter(t=>t.uid===uid).map(t=>({
 id:t.id,title:t.kind==='hatim'?'Cüz '+t.cuz:'Zikir',done:t.done,target:t.amount,overdue:t.overdue
 }));
 const hatims=(state.hatims??[]).filter(h=>!h.prayerRecorded).map((h,i)=>({
 id:h.id,title:'Hatim '+(i+1),completed:h.completed,
 available:Array.from({length:30},(_,j)=>j+1).filter(n=>!h.completed.includes(n)&&!state.tasks.some(t=>t.kind==='hatim'&&t.hatimId===h.id&&t.cuz===n))
 }));
 const slots=state.zikrSlots??[];
 const current=slots.find(s=>!s.prayerRecorded);
 const queue=(state.kind==='hatim'?state.hatims??[]:slots).filter(s=>!s.prayerRecorded);
 const turn=queue.findIndex(s=>s.id===uid);
 return {response:member?.response??'pending',deadline:state.week.endsAt,tasks,hatims,startsAt:state.week.startsAt,
 myTurn:turn<0?'—':String(turn+1),
 zikrAvailable:current?Math.max(0,current.target-current.total):0};
}
