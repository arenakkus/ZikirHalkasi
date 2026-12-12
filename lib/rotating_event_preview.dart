import 'package:flutter/material.dart';
import 'intention_picker.dart';
import 'event_restart_vote.dart';
class RotatingEventPreview extends StatefulWidget {
 const RotatingEventPreview({super.key});
 @override State<RotatingEventPreview> createState()=>_RotatingEventPreviewState();
}
class _RotatingEventPreviewState extends State<RotatingEventPreview>{
 int size=2,round=0,total=0;
 bool hatim=false,started=false;
 final Set<int> completedCuz={};
 bool? vote;
 void increment(){total++;if(total==target){round++;total=0;completedCuz.clear();}}
 String intention='Genel niyet';
 int get target=>hatim?30:100;
 int get rounds=>(6/size).ceil();
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Dönüşümlü halka denemesi')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Çevrim dışı deneme • 6 örnek katılımcı, gerçek paylaşım yok.'),
 IntentionPicker(value:intention,onChanged:(v)=>setState(()=>intention=v)),
 SwitchListTile(title:const Text('Hatim halkası'),value:hatim,onChanged:started?null:(v)=>setState(()=>hatim=v)),
 Text('Tur başına kişi: $size'),
 Slider(value:size.toDouble(),min:1,max:6,divisions:5,onChanged:started?null:(v)=>setState(()=>size=v.round())),
 if(!started)FilledButton(onPressed:()=>setState(()=>started=true),child:const Text('Denemeyi başlat')),
 if(started)...[
 Text(round>=rounds?'Etkinlik tamamlandı':'Aktif tur: ${round+1} / $rounds'),
 Text('Sizin sıranız: ${(5/size).floor()+1}. tur'),
 for(int i=0;i<rounds;i++)ListTile(title:Text('${i+1}. tur'),subtitle:Text(List.generate((6-i*size).clamp(0,size).toInt(),(j)=>'Katılımcı ${i*size+j+1}').join(', ')),trailing:Text(i<round?'Tamamlandı':i==round?'Aktif':'Bekliyor')),
 if(round<rounds)...[
 LinearProgressIndicator(value:total/target),
 Text('$total / $target'),
 if(hatim)Wrap(spacing:8,runSpacing:8,children:List.generate(30,(i)=>FilterChip(label:Text('${i+1}. cüz'),selected:completedCuz.contains(i),onSelected:completedCuz.contains(i)?null:(_)=>setState((){completedCuz.add(i);increment();})))) else FilledButton(onPressed:()=>setState(increment),child:const Text('Örnek zikir ekle')),
 ],
 if(round>=rounds)EventRestartVote(total:6,approved:vote==true?1:0,myVote:vote,onVote:(v)async{setState(()=>vote=v);}),
 OutlinedButton(onPressed:()=>setState((){started=false;round=0;total=0;completedCuz.clear();vote=null;}),child:const Text('Denemeyi sıfırla')),
 ],
 ]));
}
