import 'package:flutter/material.dart';
class GroupManagementPage extends StatefulWidget {
 const GroupManagementPage({super.key,required this.groupName});
 final String groupName;
 @override State<GroupManagementPage> createState()=>_GroupManagementPageState();
}
class _GroupManagementPageState extends State<GroupManagementPage>{
 final members=<String>['Örnek grup sahibi'];
 final pending=<String>['Örnek katılımcı 1','Örnek katılımcı 2'];
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Grup yönetimi')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text(widget.groupName,style:Theme.of(context).textTheme.titleLarge),
 const Text('Çevrim dışı deneme. Gerçek davet veya üyelik oluşturulmaz.'),
 const ListTile(leading:Icon(Icons.link),title:Text('Davet oluştur'),subtitle:Text('Güvenli sunucu bağlantısı bekleniyor.')),
 const Divider(),
 Text('Üyeler (${members.length})'),
 for(final m in members)ListTile(leading:const Icon(Icons.person_outline),title:Text(m)),
 const Divider(),
 Text('Katılım istekleri (${pending.length})'),
 for(final p in pending)Card(child:Column(children:[ListTile(title:Text(p)),Wrap(spacing:8,children:[FilledButton(onPressed:()=>setState((){pending.remove(p);members.add(p);}),child:const Text('Kabul et')),OutlinedButton(onPressed:()=>setState(()=>pending.remove(p)),child:const Text('Reddet'))])])),
 if(pending.isEmpty)const Text('Bekleyen istek yok.'),
 const Text('Üyeler yalnızca niyet başlığını görür. Dua ayrıntıları paylaşılmaz.'),
 ]));
}
