export function weeklyAdminView(state,uid){
 if(uid!==state.owner)throw Error('Forbidden');
 const members=state.week.members;
 const count=response=>members.filter(m=>m.response===response).length;
 const hatims=(state.hatims??[]).map((h,i)=>({id:h.id,name:'Niyet '+(i+1),title:'Hatim',completed:h.completed.length,prayerRecorded:h.prayerRecorded}));
 const slots=state.zikrSlots??[];
 const zikr=slots.find(s=>!s.prayerRecorded);
 return {accepted:count('accepted'),pending:count('pending'),declined:count('declined'),hatims,zikrDone:zikr?.total??0,zikrTarget:zikr?.target??0,zikrId:zikr?.id??null,outstanding:state.tasks.filter(t=>t.overdue&&t.done<t.amount).length,cycleFinished:hatims.length+slots.length>0&&hatims.every(h=>h.prayerRecorded)&&slots.every(s=>s.prayerRecorded)};
}
