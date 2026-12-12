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
 for(final g in groups)ListTile(leading:Icon(g['private']==true?Icons.lock:Icons.public),title:Text(g['name'] as String),subtitle:Text(g['kind']=='hatim'?'Hatim':'Zikir'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyMemberPage(groupId:g['id'] as String))),trailing:g['owner']==true?Row(mainAxisSize:MainAxisSize.min,children:[if(g['private']==true)IconButton(tooltip:'Davet kodu',icon:const Icon(Icons.vpn_key),onPressed:inviting.contains(g['id'])?null:()=>invite(g['id'] as String)),IconButton(tooltip:'Yönetim',icon:const Icon(Icons.settings),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WeeklyAdminPage(groupId:g['id'] as String))))]):IconButton(tooltip:'Halkadan ayrıl',icon:const Icon(Icons.exit_to_app),onPressed:leaving.contains(g['id'])?null:()=>leave(g['id'] as String))),
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:load,child:const Text('Tekrar dene')),
 if(!busy&&!failed&&next!=null)TextButton(onPressed:load,child:const Text('Daha fazla')),
 if(!busy&&!failed&&groups.isEmpty)const Text('Henüz bir halkaya üye değilsiniz.'),
 ]));
}
