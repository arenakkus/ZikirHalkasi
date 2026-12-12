// Pure test-domain state transitions; no live accounts or network.
export function newHatim(){return Array.from({length:30},(_,i)=>({number:i+1,owner:null,completed:false}));}
export function changeCuz(cuz,number,uid,action){
 if(!Number.isInteger(number)||number<1||number>30||typeof uid!=='string'||!uid)throw Error('Invalid input');
 const current=cuz[number-1];
 if(action==='claim'&&current.owner===null&&!current.completed)return cuz.map((c,i)=>i===number-1?{...c,owner:uid}:c);
 if(current.owner!==uid||current.completed)throw Error('Forbidden');
 if(action==='complete')return cuz.map((c,i)=>i===number-1?{...c,completed:true}:c);
 if(action==='release')return cuz.map((c,i)=>i===number-1?{...c,owner:null}:c);
 throw Error('Invalid action');
}
export function progress(cuz){const completed=cuz.filter(c=>c.completed).length;return {completed,remaining:30-completed,finished:completed===30};}
