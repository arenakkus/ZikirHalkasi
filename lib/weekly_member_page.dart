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
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(
 future:data,builder:(context,s){
 if(s.hasError)return Scaffold(appBar:AppBar(title:const Text('Haftalık görevler')),body:Center(child:OutlinedButton(onPressed:(){refresh().catchError((Object _){});},child:const Text('Tekrar dene'))));
 if(!s.hasData)return const Scaffold(body:Center(child:CircularProgressIndicator()));
 final d=s.data!;
 return WeeklyMemberPanel(response:d['response'] as String,myTurn:d['myTurn'] as String,
 deadline:DateTime.fromMillisecondsSinceEpoch(d['deadline'] as int),
 zikrAvailable:d['zikrAvailable'] as int,
 tasks:(d['tasks'] as List).map<WeeklyTask>((t)=>(id:t['id'] as String,title:t['title'] as String,done:t['done'] as int,target:t['target'] as int,overdue:t['overdue'] as bool)).toList(),
 hatims:(d['hatims'] as List).map<HatimSlot>((h)=>(id:h['id'] as String,title:h['title'] as String,completed:List<int>.from(h['completed'] as List),available:List<int>.from(h['available'] as List))).toList(),
 onRespond:actions.respond,onClaimCuz:actions.claimCuz,onClaimZikr:actions.claimZikr,onComplete:actions.complete);
 });
}
