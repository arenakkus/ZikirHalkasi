import 'package:flutter/material.dart';
import 'weekly_member_panel.dart';
import 'weekly_admin_panel.dart';

class WeeklyGroupPreview extends StatelessWidget {
 const WeeklyGroupPreview({super.key,required this.name,required this.hatim,required this.target,this.isPrivate=true});
 final String name;
 final bool hatim;
 final int target;
 final bool isPrivate;
 @override Widget build(BuildContext context){
 final now=DateTime.now().toUtc().add(const Duration(hours:3));
 final start=DateTime.utc(now.year,now.month,now.day).subtract(Duration(days:now.weekday%7,hours:3));
 final deadline=start.add(const Duration(days:7));
 return Scaffold(appBar:AppBar(title:Text(name)),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Yerel arayüz önizlemesi. Gerçek görevler ve üyelik henüz etkin değil.'),
 ListTile(leading:Icon(isPrivate?Icons.lock:Icons.public),title:Text(isPrivate?'Gizli halka':'Herkese açık halka'),subtitle:Text(hatim?'Hatim • 30 cüz':'Zikir • Niyet başına $target')),
 const Text('Pazar: yeni hafta • Cuma: kontrol • Cumartesi: son gün'),
 ListTile(title:const Text('Haftalık görevlerim'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyMemberPanel(response:'pending',tasks:const [],hatims:hatim?[(id:'preview',title:'Hatim 1',completed:<int>[],available:List.generate(30,(i)=>i+1))]:[],myTurn:'—',deadline:deadline,zikrAvailable:hatim?0:target)))),
 ListTile(title:const Text('Yönetici ekranı önizlemesi'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyAdminPanel(accepted:0,pending:0,declined:0,hatims:const [],zikrDone:0,zikrTarget:hatim?0:target,outstanding:0,requests:0,cycleFinished:false)))),
 ]));
 }
}
