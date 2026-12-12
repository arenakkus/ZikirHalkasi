import 'package:flutter/material.dart';
import 'weekly_api.dart';
import 'weekly_actions.dart';
import 'weekly_member_panel.dart';

class WeeklyMemberPage extends StatefulWidget {
 const WeeklyMemberPage({super.key, required this.groupId});
 final String groupId;
 @override State<WeeklyMemberPage> createState()=>_WeeklyMemberPageState();
}
class _WeeklyMemberPageState extends State<WeeklyMemberPage>{
 late final WeeklyActions actions;
 late Future<Map<String,dynamic>> data;
 Future<Map<String,dynamic>> read()=>WeeklyApi().submit(widget.groupId,'read',{'type':'read'});
 @override void initState(){
 super.initState();
 actions=WeeklyActions(widget.groupId,refresh);
 data=read();
 }
 Future<void> refresh() async {
 final next=read();
 if(mounted)setState(()=>data=next);
 await next;
 }
 bool busy=false;
 Future<void> perform(Future<void> Function() action) async {
 if(busy)return;
 setState(()=>busy=true);
 try{await action();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İşlem tamamlanamadı.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> enterZikr(String weekId) async {
 final controller=TextEditingController();
 final amount=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(
 title:const Text('Zikir görevi al'),
 content:TextField(controller:controller,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Zikir adedi')),
 actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Vazgeç')),
 TextButton(onPressed:(){final n=int.tryParse(controller.text);if(n!=null&&n>0&&n<=1000000)Navigator.pop(ctx,n);},child:const Text('Görevi al'))]));
 controller.dispose();
 if(amount!=null&&mounted)await perform(()=>actions.claimZikrV2(weekId,amount));
 }
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(
 future:data,builder:(context,s){
 if(s.hasError)return Scaffold(appBar:AppBar(title:const Text('Haftalık görevler')),body:Center(child:OutlinedButton(onPressed:(){refresh().catchError((Object _){});},child:const Text('Tekrar dene'))));
 if(!s.hasData)return const Scaffold(body:Center(child:CircularProgressIndicator()));
 final d=s.data!;
 if(WeeklyApi.v2Enabled){
 final weekId=d['weekId'] as String;
 return Scaffold(appBar:AppBar(title:Text(d['name'] as String)),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text('Haftalık hedef: ${d['target']}'),
 Text('Katılım: ${d['response']}'),
 Text('Bitiş: ${DateTime.fromMillisecondsSinceEpoch(d['deadline'] as int).toLocal()}'),
 for(final accept in [true,false]) OutlinedButton(onPressed:() async {
 try{await actions.respondV2(weekId,accept);}catch(_){if(mounted)ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content:Text('İşlem tamamlanamadı.')));}
 },child:Text(accept?'Katılıyorum':'Katılmıyorum')),
 if(d['kind']=='zikr') OutlinedButton(onPressed:busy||d['response']!='accepted'?null:()=>enterZikr(weekId),child:const Text('Zikir görevi al')),
 for(final slot in (d['intentions'] as List)) ...[
 const Divider(),
 Text('Niyet ${slot['order']}'),
 if(d['kind']=='hatim') ...[
 Text('${slot['completedCount']} / 30 cüz tamamlandı'),
 Wrap(spacing:4,children:[for(final n in (slot['available'] as List)) OutlinedButton(
 onPressed:d['response']!='accepted'?null:()=>perform(()=>actions.claimCuzV2(weekId,slot['id'] as String,n as int)),
 child:Text('$n'))]),
 for(final n in (slot['mine'] as List)) OutlinedButton(onPressed:()=>perform(()=>actions.completeCuzV2(slot['id'] as String,n as int)),child:Text('$n. cüzü tamamladım'))
 ] else Text('${slot['total']} / ${slot['target']} zikir')
 ]
 ]));
 }
 return WeeklyMemberPanel(response:d['response'] as String,myTurn:d['myTurn'] as String,
 deadline:DateTime.fromMillisecondsSinceEpoch(d['deadline'] as int),
 zikrAvailable:d['zikrAvailable'] as int,
 tasks:(d['tasks'] as List).map<WeeklyTask>((t)=>(id:t['id'] as String,title:t['title'] as String,done:t['done'] as int,target:t['target'] as int,overdue:t['overdue'] as bool)).toList(),
 hatims:(d['hatims'] as List).map<HatimSlot>((h)=>(id:h['id'] as String,title:h['title'] as String,completed:List<int>.from(h['completed'] as List),available:List<int>.from(h['available'] as List))).toList(),
 onRespond:actions.respond,onClaimCuz:actions.claimCuz,onClaimZikr:actions.claimZikr,onComplete:actions.complete);
 });
}
