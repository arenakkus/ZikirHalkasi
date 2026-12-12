export function canClaimTask({activeMember,accepted,outstanding,actor,owner,exception=false}){
 if(!Number.isSafeInteger(outstanding)||outstanding<0)throw Error('Invalid outstanding count');
 return activeMember===true&&accepted===true&&(outstanding===0||(exception===true&&typeof owner==='string'&&owner.length>0&&actor===owner));
}
export function isOutstanding(task,now){
 if(!Number.isSafeInteger(task.deadline)||!Number.isSafeInteger(now))throw Error('Invalid deadline');
 if(typeof task.done==='boolean')return now>=task.deadline&&!task.done;
 if(!Number.isSafeInteger(task.done)||!Number.isSafeInteger(task.amount)||task.done<0||task.amount<1||task.done>task.amount)throw Error('Invalid progress');
 return now>=task.deadline&&task.done<task.amount;
}
