// Pure domain prototype; authorization and persistence belong to trusted server.
export function assignTask(tasks,task,{member,managerAssigned=false}){
 if(!member||!task.id||!task.uid||!task.groupId||!Number.isSafeInteger(task.amount)||task.amount<1||!Number.isSafeInteger(task.deadline)||!['hatim','zikr'].includes(task.kind))throw Error('Invalid task');
 if(task.kind==='hatim'&&(task.amount!==1||!task.hatimId||!Number.isInteger(task.cuz)||task.cuz<1||task.cuz>30))throw Error('Invalid cuz');
 if(tasks.some(t=>t.id===task.id))throw Error('Duplicate task');
 if(task.kind==='hatim'&&tasks.some(t=>t.kind==='hatim'&&t.groupId===task.groupId&&t.hatimId===task.hatimId&&t.cuz===task.cuz))throw Error('Cuz already assigned');
 if(!managerAssigned&&tasks.some(t=>t.uid===task.uid&&t.overdue&&t.done<t.amount))throw Error('Outstanding tasks');
 return [...tasks,{...task,done:0,overdue:false}];
}
export function closeWeek(tasks,now){
 return tasks.map(t=>({...t,overdue:t.done<t.amount&&now>=t.deadline}));
}
export function completeTask(tasks,id,uid,amount){
 const t=tasks.find(t=>t.id===id&&t.uid===uid);
 if(!t||!Number.isSafeInteger(amount)||amount<1||amount>t.amount-t.done)throw Error('Invalid completion');
 return tasks.map(x=>x.id===id?{...x,done:x.done+amount,overdue:x.overdue&&x.done+amount<x.amount}:x);
}
export function outstanding(tasks,uid){
 return tasks.filter(t=>t.uid===uid&&t.overdue&&t.done<t.amount).map(t=>({id:t.id,kind:t.kind,remaining:t.amount-t.done}));
}
export function reminderRecipients(tasks,groupId,now){
 return [...new Set(tasks.filter(t=>t.groupId===groupId&&t.done<t.amount&&now>=t.deadline-2*86400000&&now<t.deadline).map(t=>t.uid))];
}
