// Test-domain projection. Only approved generic intention titles are shared.
export const intentionTitles=['Ailem için dua','Eşim için dua','Çocuklarım için dua','Sağlık için dua','Hayırlı işler için dua','Genel niyet'];
export function eventView(event,members,uid){
 const ids=event.state.rounds.flatMap(r=>r.beneficiaries);
 if(!ids.includes(uid)||members[uid]?.active!==true)throw Error('Forbidden');
 const own=event.state.rounds.findIndex(r=>r.beneficiaries.includes(uid));
 return {kind:event.kind,current:event.state.current+1,myTurn:own+1,finished:event.state.finished,
 rounds:event.state.rounds.map((r,i)=>({number:i+1,total:r.total,target:r.target,
 status:r.total===r.target?'completed':i===event.state.current?'active':'waiting',
 beneficiaries:r.beneficiaries.map(id=>({name:members[id]?.active===true?'Katılımcı '+(ids.indexOf(id)+1):'Ayrılan katılımcı',title:members[id]?.active===true&&intentionTitles.includes(members[id]?.intentionTitle)?members[id].intentionTitle:'Genel niyet',isMe:id===uid}))}))};
}
