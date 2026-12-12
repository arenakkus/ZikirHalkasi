import 'package:flutter/material.dart';
import 'weekly_api.dart';
import 'weekly_actions.dart';
import 'weekly_admin_panel.dart';

class WeeklyAdminPage extends StatefulWidget {
 const WeeklyAdminPage({super.key,required this.groupId});
 final String groupId;
 @override State<WeeklyAdminPage> createState()=>_WeeklyAdminPageState();
}
class _WeeklyAdminPageState extends State<WeeklyAdminPage>{
 late final WeeklyActions actions;
 late Future<Map<String,dynamic>> data;
 bool busy=false;
 Future<Map<String,dynamic>> read()=>WeeklyApi().submit(widget.groupId,'read',{'type':'adminRead'});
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
 Future<void> run(Future<void> Function() action) async {
 if(busy)return;
 setState(()=>busy=true);
 try{await action();}catch(_){
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İşlem tamamlanamadı.')));
 }finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(
 future:data,builder:(context,s){
 if(s.hasError)return Scaffold(appBar:AppBar(title:const Text('Grup yönetimi')),body:Center(child:OutlinedButton(onPressed:()=>run(refresh),child:const Text('Tekrar dene'))));
 if(!s.hasData)return const Scaffold(body:Center(child:CircularProgressIndicator()));
 final d=s.data!;
 if(WeeklyApi.v2Enabled){
 return Scaffold(appBar:AppBar(title:Text(d['name'] as String)),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text('Üye sayısı: ${d['memberCount']}'),
 Text(d['closingVerified']==true?'Kapanış doğrulandı':'Kapanış doğrulanmadı'),
 for(final slot in (d['intentions'] as List)) ...[
 const Divider(),
 Text('Niyet ${slot['order']}'),
 Text(d['kind']=='hatim'?'${slot['completedCount']} / 30 cüz':'${slot['total']} / ${slot['target']} zikir'),
 OutlinedButton(onPressed:busy||!(d['kind']=='hatim'?slot['completedCount']==30:slot['total']==slot['target'])?null:()=>run(() async {
 final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Dua kaydı'),content:const Text('Duanın yapıldığını onaylıyor musunuz?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Onayla'))]));
 if(confirmed==true)await actions.prayerV2(slot['id'] as String);
 }),child:const Text('Dua yapıldı'))
 ],
 OutlinedButton(onPressed:()=>run(refresh),child:const Text('Yenile'))
 ]));
 }
 final rows=d['hatims'] as List;
 return WeeklyAdminPanel(accepted:d['accepted'] as int,pending:d['pending'] as int,declined:d['declined'] as int,
 hatims:rows.map<({String name,String title,int completed,bool prayerRecorded})>((h)=>(name:h['name'] as String,title:h['title'] as String,completed:h['completed'] as int,prayerRecorded:h['prayerRecorded'] as bool)).toList(),
 zikrDone:d['zikrDone'] as int,zikrTarget:d['zikrTarget'] as int,outstanding:d['outstanding'] as int,requests:0,cycleFinished:d['cycleFinished'] as bool,
 onZikrPrayer:busy||d['zikrId']==null||d['zikrDone']==0?null:()=>run(()=>actions.zikrPrayer(d['zikrId'] as String)),
 onPrayer:busy?null:(i)=>run(()=>actions.prayer(rows[i]['id'] as String)));
 });
}
