import 'weekly_notification_preferences.dart';
import 'weekly_my_tasks_page.dart';
import 'package:flutter/services.dart';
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
 final inviting=<String>{},leaving=<String>{};
 Future<void> leave(String id) async {
 if(leaving.contains(id))return;
 setState(()=>leaving.add(id));
 try{
 final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Halkadan ayrıl'),content:const Text('Üyeliğiniz sona erecek. Önceki görev kayıtlarınız korunacak.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Vazgeç')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Ayrıl'))]));
 if(confirmed!=true||!mounted)return;
 final result=await WeeklyApi().submit(id,'',{'type':'leaveGroup'});
 if(result['left']!=true)throw StateError('Rejected');
 if(!mounted)return;
 setState(()=>groups.removeWhere((g)=>g['id']==id));
 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Halkadan ayrıldınız.')));
 }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ayrılma işlemi doğrulanamadı.')));}
 finally{if(mounted)setState(()=>leaving.remove(id));}
 }
 Future<void> invite(String id) async {
 if(inviting.contains(id))return;
 setState(()=>inviting.add(id));
 try{
 final result=await WeeklyApi().submit(id,'',{'type':'invite'});
 final code=result['code'];
 if(code is! String||code.isEmpty)throw StateError('Invalid response');
 if(!mounted)return;
 await showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('Davet kodu'),content:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Tek kullanımlık, 24 saat geçerli. Yalnızca davet etmek istediğiniz kişiyle paylaşın.'),SelectableText(code)]),actions:[TextButton(onPressed:() async {await Clipboard.setData(ClipboardData(text:code));if(c.mounted)Navigator.pop(c);},child:const Text('Kopyala')),TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Kapat'))]));
 }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Davet kodu oluşturulamadı.')));}
 finally{if(mounted)setState(()=>inviting.remove(id));}
 }
 final managing=<String>{};
 Future<void> manage(String id) async {
 if(managing.contains(id))return;
 setState(()=>managing.add(id));
 try{
 int offset=0;
 while(mounted){
 final result=await WeeklyApi().submit(id,'',{'type':'managementMembers','offset':offset});
 if(!mounted)return;
 final members=(result['members'] as List).map((m)=>Map<String,dynamic>.from(m as Map)).toList();
 final selected=await showDialog<String>(context:context,builder:(c)=>SimpleDialog(title:const Text('Yönetici adayı seç'),children:[
 for(final m in members)if(m['owner']!=true)SimpleDialogOption(onPressed:()=>Navigator.pop(c,m['id'] as String),child:Text(m['label'] as String)),
 if(result['next']!=null)SimpleDialogOption(onPressed:()=>Navigator.pop(c,''),child:const Text('Sonraki üyeler')),
 SimpleDialogOption(onPressed:()=>Navigator.pop(c),child:const Text('Vazgeç'))]));
 if(selected==null||!mounted)return;
 if(selected.isEmpty){offset=result['next'] as int;continue;}
 final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Yönetici devri teklifi'),content:const Text('Seçilen üye kabul edene kadar yönetici olarak kalacaksınız.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Teklif gönder'))]));
 if(confirmed!=true||!mounted)return;
 final response=await WeeklyApi().submit(id,'',{'type':'transferOwner','nextOwner':selected});
 if(response['offered']!=true)throw StateError('Rejected');
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Yönetici devri teklifi oluşturuldu.')));
 break;
 }
 }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İşlem doğrulanamadı.')));}
 finally{if(mounted)setState(()=>managing.remove(id));}
 }
 Future<void> respond(Map<String,dynamic> g,bool accept) async {
 final id=g['id'] as String;
 if(managing.contains(id))return;
 setState(()=>managing.add(id));
 try{
 final result=await WeeklyApi().submit(id,'',{'type':'respondOwnerOffer','accept':accept});
 if(result['accepted']!=accept)throw StateError('Rejected');
 if(mounted)setState((){g['ownerOffer']=false;if(accept)g['owner']=true;});
 }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Teklif yanıtı doğrulanamadı.')));}
 finally{if(mounted)setState(()=>managing.remove(id));}
 }
 bool busy=false,failed=false;
 @override void initState(){super.initState();load();}
 Future<void> load({bool reset=false}) async{
 if(busy)return;
 setState((){busy=true;failed=false;});
 try{
 final r=await WeeklyApi().submit('','',{'type':'myGroups','after':reset?null:next});
 if(!mounted)return;
 setState((){if(reset)groups.clear();groups.addAll((r['groups'] as List).map((g)=>Map<String,dynamic>.from(g as Map)));next=r['next'] as String?;});
 }catch(_){if(mounted)setState(()=>failed=true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Halkalarım'),actions:[IconButton(tooltip:'Yenile',icon:const Icon(Icons.refresh),onPressed:busy?null:()=>load(reset:true)),IconButton(tooltip:'Bildirim tercihleri',icon:const Icon(Icons.notifications_outlined),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const WeeklyNotificationPreferences()))),IconButton(tooltip:'Görevlerim',icon:const Icon(Icons.checklist),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const WeeklyMyTasksPage())))]),body:ListView(padding:const EdgeInsets.all(16),children:[
 for(final g in groups)...[ListTile(leading:Icon(g['private']==true?Icons.lock:Icons.public),title:Text(g['name'] as String),subtitle:Text(g['kind']=='hatim'?'Hatim':'Zikir'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyMemberPage(groupId:g['id'] as String))),trailing:g['owner']==true?Row(mainAxisSize:MainAxisSize.min,children:[IconButton(tooltip:'Yönetici devri',icon:const Icon(Icons.manage_accounts),onPressed:managing.contains(g['id'])?null:()=>manage(g['id'] as String)),if(g['private']==true)IconButton(tooltip:'Davet kodu',icon:const Icon(Icons.vpn_key),onPressed:inviting.contains(g['id'])?null:()=>invite(g['id'] as String)),IconButton(tooltip:'Yönetim',icon:const Icon(Icons.settings),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyAdminPage(groupId:g['id'] as String))))]):IconButton(tooltip:'Halkadan ayrıl',icon:const Icon(Icons.exit_to_app),onPressed:leaving.contains(g['id'])?null:()=>leave(g['id'] as String))),
 if(g['ownerOffer']==true)Card(child:Column(children:[const Text('Yönetici olma teklifi'),Wrap(children:[TextButton(onPressed:managing.contains(g['id'])?null:()=>respond(g,false),child:const Text('Reddet')),FilledButton(onPressed:managing.contains(g['id'])?null:()=>respond(g,true),child:const Text('Kabul et'))])])),
 ],
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:load,child:const Text('Tekrar dene')),
 if(!busy&&!failed&&next!=null)TextButton(onPressed:load,child:const Text('Daha fazla')),
 if(!busy&&!failed&&groups.isEmpty)const Text('Henüz bir halkaya üye değilsiniz.'),
 ]));
}
