import 'package:flutter/material.dart';
import 'weekly_api.dart';
import 'weekly_actions.dart';

class WeeklyMyTasksPage extends StatefulWidget {
 const WeeklyMyTasksPage({super.key});
 @override State<WeeklyMyTasksPage> createState()=>_WeeklyMyTasksPageState();
}
class _WeeklyMyTasksPageState extends State<WeeklyMyTasksPage>{
 final tasks=<Map<String,dynamic>>[];
 final actions=<String,WeeklyActions>{};
 String? next;
 bool busy=false,failed=false,saving=false;
 @override void initState(){super.initState();load();}
 Future<void> load({bool reset=false}) async{
 if(busy)return;
 setState((){busy=true;failed=false;});
 try{
 final r=await WeeklyApi().submit('','',{'type':'myTasks','after':reset?null:next});
 if(!mounted)return;
 setState((){if(reset)tasks.clear();tasks.addAll((r['tasks'] as List).map((t)=>Map<String,dynamic>.from(t as Map)));next=r['next'] as String?;});
 }catch(_){if(mounted)setState(()=>failed=true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> complete(Map<String,dynamic> t) async{
 if(saving||busy)return;
 setState(()=>saving=true);
 try{
 final remaining=(t['target'] as int)-(t['done'] as int);
 int? partial;
 if(WeeklyApi.v2Enabled&&t['kind']=='zikr'){
 partial=await showDialog<int>(context:context,builder:(c){
 String value='';
 return AlertDialog(title:const Text('Tamamlanan zikir'),content:TextField(keyboardType:TextInputType.number,onChanged:(v)=>value=v,decoration:InputDecoration(labelText:'Tamamlanan adet',helperText:'Kalan: $remaining')),actions:[
 TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Vazgeç')),
 FilledButton(onPressed:(){final n=int.tryParse(value);if(n!=null&&n>0&&n<=remaining)Navigator.pop(c,n);},child:const Text('Kaydet'))]);
 });
 if(partial==null||!mounted)return;
 }
 final amount=partial??await showDialog<int>(context:context,builder:(c)=>AlertDialog(title:const Text('Görev tamamlama'),content:Text('Kalan $remaining birimi tamamladığınızı onaylıyor musunuz?'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(c,remaining),child:const Text('Onayla'))]));
 if(amount==null||!mounted)return;
 final group=t['groupId'] as String;
 final action=actions.putIfAbsent(group,()=>WeeklyActions(group,() async {}));
 final id=t['taskId'] as String;
 if(WeeklyApi.v2Enabled){
 if(t['kind']=='zikr'){await action.completeZikrV2(id,amount);}
 else{
 final split=id.lastIndexOf('_');
 if(split<1)throw StateError('Invalid task');
 await action.completeCuzV2(id.substring(0,split),int.parse(id.substring(split+1)));
 }
 }else{await action.complete(id,amount);}
 if(mounted){setState(()=>t['done']=(t['done'] as int)+amount);await load(reset:true);}
 }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İşlem doğrulanamadı.')));}
 finally{if(mounted)setState(()=>saving=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Görevlerim'),actions:[IconButton(onPressed:busy||saving?null:()=>load(reset:true),icon:const Icon(Icons.refresh))]),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Kişisel görev kayıtlarınız yalnızca size gösterilir.'),
 for(final t in tasks)ListTile(title:Text(t['kind']=='hatim'?'Cüz görevi':'Zikir görevi'),subtitle:Text("${t['done']} / ${t['target']}"),trailing:t['done']==t['target']?const Icon(Icons.check_circle):TextButton(onPressed:saving||busy?null:()=>complete(t),child:const Text('Tamamla'))),
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:()=>load(reset:true),child:const Text('Tekrar dene')),
 if(!busy&&!failed&&next!=null)TextButton(onPressed:saving?null:()=>load(),child:const Text('Daha fazla')),
 if(!busy&&!failed&&tasks.isEmpty)const Text('Henüz görev kaydınız yok.'),
 ]));
}
