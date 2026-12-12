// Pure prototype. Contributions are credited once; prayer closes a beneficiary allocation.
export function creditZikr(slots,amount){
 if(!Number.isSafeInteger(amount)||amount<1)throw Error('Invalid amount');
 let remaining=amount;
 const next=slots.map(s=>{
 if(s.prayerRecorded||remaining===0)return s;
 if(!Number.isSafeInteger(s.target)||s.target<1||!Number.isSafeInteger(s.total)||s.total<0||s.total>s.target)throw Error('Invalid slot');
 const delta=Math.min(remaining,s.target-s.total);
 remaining-=delta;
 return {...s,total:s.total+delta};
 });
 return {slots:next,unallocated:remaining};
}
export function closeZikrSlot(slots,id,{weeklyClosing=false}={}){
 const s=slots.find(x=>x.id===id);
 if(!s||s.prayerRecorded||s.total<=0||(!weeklyClosing&&s.total<s.target))throw Error('Not ready');
 return slots.map(x=>x.id===id?{...x,prayerRecorded:true,prayerAmount:x.total}:x);
}
export function remainingTarget(slot){return Math.max(0,slot.target-slot.total);}
