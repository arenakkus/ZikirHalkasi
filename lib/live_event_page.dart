import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'event_progress_service.dart';
import 'pending_event_operation.dart';

class LiveEventPage extends StatefulWidget {
 const LiveEventPage({super.key,required this.pending});
 final PendingEventOperation pending;
 @override State<LiveEventPage> createState()=>_LiveEventPageState();
}
class _LiveEventPageState extends State<LiveEventPage>{
 final service=EventProgressService();
 Timer? timer;
 Map<String,dynamic>? data;
 bool busy=false,connected=false;
 @override void initState(){super.initState();if(EventProgressService.enabled){refresh();timer=Timer.periodic(const Duration(seconds:20),(_)=>refresh());}}
 @override void dispose(){timer?.cancel();super.dispose();}
 Future<void> refresh({bool contribute=false}) async {
 if(busy||!EventProgressService.enabled||FirebaseAuth.instance.currentUser?.uid!=widget.pending.uid)return;
 setState(()=>busy=true);
 try{
 if(contribute){
 final d=data;
 if(d==null||d['finished']==true||d['kind']!='zikr')return;
 await widget.pending.queueProgress((d['current'] as int)-1,1);
 }
 await widget.pending.sync(service,widget.pending.uid);
 final next=await service.read(widget.pending.eventId);
 if(mounted)setState((){data=next;connected=true;});
 }catch(_){if(mounted)setState(()=>connected=false);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){
 final d=data;
 return Scaffold(appBar:AppBar(title:const Text('Ortak etkinlik')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text(!EventProgressService.enabled?'Canlı bağlantı kapalı':connected?'Son bağlantı başarılı':'Bağlantı veya işlem onayı bekleniyor'),
 if(d!=null)...[
 Text('Tur: ${d['current']} • Sizin sıranız: ${d['myTurn']}'),
 for(final r in (d['rounds'] as List))ListTile(title:Text('Tur ${r['number']}'),subtitle:Text('${r['total']} / ${r['target']}')),
 if(d['kind']=='zikr'&&d['finished']!=true)FilledButton(onPressed:busy||!connected?null:()=>refresh(contribute:true),child:const Text('1 zikir katkısı ekle')),
 ],
 OutlinedButton(onPressed:busy||!EventProgressService.enabled?null:()=>refresh(),child:const Text('Yeniden eşitle')),
 const Text('Üyeler yalnızca niyet başlığını görür; dua ayrıntıları paylaşılmaz.'),
 ]));}
}
