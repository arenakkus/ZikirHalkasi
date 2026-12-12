import 'package:flutter/material.dart';
import 'weekly_api.dart';
import 'weekly_member_page.dart';
import 'weekly_admin_page.dart';

class WeeklyMyGroupsPage extends StatefulWidget {
 const WeeklyMyGroupsPage({super.key});
 @override State<WeeklyMyGroupsPage> createState()=>_WeeklyMyGroupsPageState();
}
class _WeeklyMyGroupsPageState extends State<WeeklyMyGroupsPage>{
 final groups=<Map<String,dynamic>>[];
 String? next;
 bool busy=false,failed=false;
 @override void initState(){super.initState();load();}
 Future<void> load() async{
 if(busy)return;
 setState((){busy=true;failed=false;});
 try{
 final r=await WeeklyApi().submit('','',{'type':'myGroups','after':next});
 if(!mounted)return;
 setState((){groups.addAll((r['groups'] as List).map((g)=>Map<String,dynamic>.from(g as Map)));next=r['next'] as String?;});
 }catch(_){if(mounted)setState(()=>failed=true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Halkalarım')),body:ListView(padding:const EdgeInsets.all(16),children:[
 for(final g in groups)ListTile(leading:Icon(g['private']==true?Icons.lock:Icons.public),title:Text(g['name'] as String),subtitle:Text(g['kind']=='hatim'?'Hatim':'Zikir'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyMemberPage(groupId:g['id'] as String))),trailing:g['owner']==true?IconButton(tooltip:'Yönetim',icon:const Icon(Icons.settings),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyAdminPage(groupId:g['id'] as String)))):null),
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:load,child:const Text('Tekrar dene')),
 if(!busy&&!failed&&next!=null)TextButton(onPressed:load,child:const Text('Daha fazla')),
 if(!busy&&!failed&&groups.isEmpty)const Text('Henüz bir halkaya üye değilsiniz.'),
 ]));
}
