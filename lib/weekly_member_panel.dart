import 'package:flutter/material.dart';

typedef WeeklyTask = ({String id,String title,int done,int target,bool overdue});
typedef HatimSlot = ({String id,String title,List<int> completed,List<int> available});

class WeeklyMemberPanel extends StatefulWidget {
 const WeeklyMemberPanel({super.key,required this.response,required this.tasks,required this.hatims,required this.myTurn,required this.deadline,required this.zikrAvailable,this.onRespond,this.onClaimCuz,this.onClaimZikr,this.onComplete});
 final String response,myTurn;
 final DateTime deadline;
 final List<WeeklyTask> tasks;
 final List<HatimSlot> hatims;
 final int zikrAvailable;
 final Future<void> Function(bool)? onRespond;
 final Future<void> Function(String,int)? onClaimCuz,onComplete;
 final Future<void> Function(int)? onClaimZikr;
 @override State<WeeklyMemberPanel> createState()=>_WeeklyMemberPanelState();
}
class _WeeklyMemberPanelState extends State<WeeklyMemberPanel>{
 bool busy=false;
 Future<void> run(Future<void> Function() action) async {
 if(busy)return;
 setState(()=>busy=true);
 try{await action();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İşlem tamamlanamadı. Tekrar deneyebilirsiniz.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> amountDialog(int max,Future<void> Function(int) action) async {
 final controller=TextEditingController();
 final amount=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(title:Text('Miktar (1–$max)'),content:TextField(controller:controller,keyboardType:TextInputType.number),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Vazgeç')),TextButton(onPressed:(){final n=int.tryParse(controller.text);if(n!=null&&n>0&&n<=max)Navigator.pop(ctx,n);},child:const Text('Onayla'))]));
 controller.dispose();
 if(amount!=null&&mounted)await run(()=>action(amount));
 }
 @override Widget build(BuildContext context){
 final w=widget;
 final debt=w.tasks.any((t)=>t.overdue&&t.done<t.target);
 final canClaim=!busy&&!debt&&w.response=='accepted'&&DateTime.now().isBefore(w.deadline);
 return Scaffold(appBar:AppBar(title:const Text('Haftalık görevlerim')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text('Bitiş: ${w.deadline.toLocal()}'),
 Text('Niyet sıram: ${w.myTurn}'),
 Text('Katılım: ${w.response=='accepted'?'Onaylandı':w.response=='declined'?'Bu hafta katılmıyor':'Onay bekliyor'}'),
 if(w.response=='pending')Wrap(spacing:8,children:[FilledButton(onPressed:busy||w.onRespond==null?null:()=>run(()=>w.onRespond!(true)),child:const Text('Katıl')),OutlinedButton(onPressed:busy||w.onRespond==null?null:()=>run(()=>w.onRespond!(false)),child:const Text('Bu hafta katılmayacağım'))]),
 if(debt)const Text('Önceki görevleriniz bulunuyor. Bunları tamamlayabilir veya yöneticiden istisna isteyebilirsiniz.'),
 for(final t in w.tasks)Card(child:ListTile(title:Text(t.title),subtitle:Text('${t.done}/${t.target}${t.overdue&&t.done<t.target?' • Önceki haftadan kalan':''}'),trailing:t.done<t.target?TextButton(onPressed:busy||w.onComplete==null?null:()=>amountDialog(t.target-t.done,(n)=>w.onComplete!(t.id,n)),child:const Text('İlerle')):const Icon(Icons.check_circle))),
 for(final h in w.hatims)...[
 Text(h.title,style:Theme.of(context).textTheme.titleMedium),
 Wrap(spacing:4,children:List.generate(30,(i){final n=i+1;return FilterChip(label:Text('$n'),selected:h.completed.contains(n),onSelected:canClaim&&h.available.contains(n)&&!h.completed.contains(n)&&w.onClaimCuz!=null?(_)=>run(()=>w.onClaimCuz!(h.id,n)):null);})),
 ],
 if(w.zikrAvailable>0)OutlinedButton(onPressed:canClaim&&w.onClaimZikr!=null?()=>amountDialog(w.zikrAvailable,w.onClaimZikr!):null,child:const Text('Zikir görevi al')),
 const Text('Dua ayrıntıları paylaşılmaz; yalnızca niyet başlıkları gösterilir.'),
 ]));}
}
