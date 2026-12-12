import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'private_prayer_store.dart';

class PrivatePrayerPage extends StatefulWidget {
 const PrivatePrayerPage({super.key});
 @override
 State<PrivatePrayerPage> createState()=>_PrivatePrayerPageState();
}
class _PrivatePrayerPageState extends State<PrivatePrayerPage>{
 final store=PrivatePrayerStore();
 List<Map<String,dynamic>> items=[];
 bool busy=true;
 String? error;
 @override
 StreamSubscription<User?>? subscription;
 bool accountChanged=false;
 void initState(){super.initState();if(AuthService.enabled){subscription=FirebaseAuth.instance.authStateChanges().listen((user){if(mounted&&user?.uid!=store.uid)setState((){accountChanged=true;items=[];});});}load();}
 @override void dispose(){subscription?.cancel();super.dispose();}
 Future<void> load() async {
 try {final data=await store.read();if(mounted&&!accountChanged)setState((){items=data;busy=false;error=null;});}
 catch(_){if(mounted)setState((){busy=false;error='Liste okunamadı.';});}
 }
 Future<void> save(List<Map<String,dynamic>> next) async {
 setState(()=>busy=true);
 try{await store.save(next);if(mounted&&!accountChanged)setState(()=>items=next);}
 catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kaydedilemedi.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> edit([int? index]) async {
 String value=index==null?'':items[index]['title'].toString();
 final result=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Dua notu'),content:TextFormField(initialValue:value,maxLength:500,maxLines:4,onChanged:(v)=>value=v),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Vazgeç')),TextButton(onPressed:()=>Navigator.pop(ctx,value.trim()),child:const Text('Kaydet'))]));
 if(!mounted||accountChanged||result==null||result.isEmpty)return;
 final next=List<Map<String,dynamic>>.of(items);
 if(index==null){next.add({'title':result});}else{next[index]={...next[index],'title':result};}
 await save(next);
 }
 @override
 Widget build(BuildContext context)=>accountChanged?Scaffold(appBar:AppBar(title:const Text('Dualarım')),body:const Center(child:Text('Hesap değişti. Lütfen ekranı yeniden açın.'))):Scaffold(appBar:AppBar(title:const Text('Dualarım')),floatingActionButton:FloatingActionButton(onPressed:busy||error!=null?null:()=>edit(),child:const Icon(Icons.add)),body:busy?const Center(child:CircularProgressIndicator()):error!=null?Center(child:TextButton(onPressed:load,child:Text(error!))):ListView(children:[const ListTile(title:Text('Kişisel dua notları'),subtitle:Text('Bu notlar sunucuya gönderilmez. Cihazda şifrelenmemiş olarak saklanır.')),for(int i=0;i<items.length;i++)ListTile(title:Text(items[i]['title'].toString()),onTap:()=>edit(i),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>save(List<Map<String,dynamic>>.of(items)..removeAt(i))))]));
}
