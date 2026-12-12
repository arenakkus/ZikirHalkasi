import 'package:flutter/material.dart';
import 'weekly_api.dart';

class WeeklyDirectoryPage extends StatefulWidget {
 const WeeklyDirectoryPage({super.key});
 @override State<WeeklyDirectoryPage> createState()=>_WeeklyDirectoryPageState();
}
class _WeeklyDirectoryPageState extends State<WeeklyDirectoryPage>{
 final api=WeeklyApi();
 final groups=<Map<String,dynamic>>[];
 String? next;
 bool busy=false,failed=false;
 String filter='all',search='';
 final joining=<String>{},joined=<String>{};
 Future<void> join(String id) async {
 if(joining.contains(id)||joined.contains(id))return;
 setState(()=>joining.add(id));
 try{final result=await api.submit(id,'',{'type':'joinPublic'});if(result['joined']!=true)throw StateError('Rejected');if(!mounted)return;setState(()=>joined.add(id));ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Halkaya katıldınız. Haftalık katılım ayrıca onaylanır.')));}
 catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Katılım gerçekleştirilemedi. Tekrar deneyin.')));}
 finally{if(mounted)setState(()=>joining.remove(id));}
 }
 @override void initState(){super.initState();load();}
 Future<void> load() async{
 if(busy)return;
 setState((){busy=true;failed=false;});
 try{
 final result=await api.submit('','',{'type':'directory','after':next,'limit':30});
 if(!mounted)return;
 setState((){
 groups.addAll((result['groups'] as List).map((g)=>Map<String,dynamic>.from(g as Map)));
 next=result['next'] as String?;
 });
 }catch(_){if(mounted)setState(()=>failed=true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Halkaları keşfet')),body:ListView(padding:const EdgeInsets.all(16),children:[
 TextField(decoration:const InputDecoration(hintText:'Yüklenen halkalarda ara',prefixIcon:Icon(Icons.search)),onChanged:(v)=>setState(()=>search=v)),
 Wrap(spacing:8,children:[for(final f in ['all','hatim','zikr'])ChoiceChip(label:Text(f=='all'?'Tümü':f=='hatim'?'Hatim':'Zikir'),selected:filter==f,onSelected:(_)=>setState(()=>filter=f))]),
 for(final g in groups.where((g)=>(filter=='all'||g['kind']==filter)&&(g['name'] as String).toLowerCase().contains(search.toLowerCase())))
 ListTile(leading:const Icon(Icons.public),title:Text(g['name'] as String),subtitle:Text('${g['kind']=='hatim'?'Hatim':'Zikir'} • ${g['memberCount']} üye'),trailing:TextButton(onPressed:joining.contains(g['id'])||joined.contains(g['id'])?null:()=>join(g['id'] as String),child:Text(joined.contains(g['id'])?'Üyesiniz':joining.contains(g['id'])?'Bekleyin':'Katıl'))),
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:load,child:const Text('Bağlantı kurulamadı. Tekrar dene')),
 if(!busy&&!failed&&next!=null)TextButton(onPressed:load,child:const Text('Daha fazla halka')),
 if(!busy&&!failed&&groups.isEmpty)const Text('Henüz açık halka bulunamadı.'),
 ]));
}
