import 'package:flutter/material.dart';
import 'profile_service.dart';

String profileInitials(String nickname) {
 final value=nickname.trim().replaceAll('i','İ').replaceAll('ı','I').toUpperCase();
 final initials=value.characters.take(2).join();
 return initials.isEmpty?'?':initials;
}

class AccountProfilePage extends StatefulWidget {
 const AccountProfilePage({super.key});
 @override State<AccountProfilePage> createState()=>_AccountProfilePageState();
}
class _AccountProfilePageState extends State<AccountProfilePage>{
 final service=ProfileService();
 final nickname=TextEditingController();
 bool busy=true,failed=false;
 @override void initState(){super.initState();load();}
 @override void dispose(){nickname.dispose();super.dispose();}
 Future<void> load() async{
 if(mounted)setState((){busy=true;failed=false;});
 try{final data=await service.read();if(mounted)nickname.text=data?['nickname'] as String? ?? '';}
 catch(_){if(mounted)setState(()=>failed=true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> save() async{
 if(busy||failed)return;
 setState(()=>busy=true);
 try{await service.saveNickname(nickname.text);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profil kaydedildi.')));}
 catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profil kaydedilemedi.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Hesap profilim')),body:ListView(padding:const EdgeInsets.all(24),children:[
 Center(child:CircleAvatar(radius:42,backgroundColor:const Color(0xff205b48),foregroundColor:Colors.white,child:Text(profileInitials(nickname.text),style:const TextStyle(fontSize:28)))),
 const SizedBox(height:24),
 const Text('Gerçek adınız yerine bir takma ad kullanabilirsiniz.'),
 TextField(controller:nickname,enabled:!busy&&!failed,maxLength:30,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Kullanıcı adı')),
 FilledButton(onPressed:busy||failed||nickname.text.trim().isEmpty?null:save,child:const Text('Kaydet')),
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:load,child:const Text('Tekrar dene')),
 const Text('Hesap fotoğrafı yükleme henüz etkin değil.')
 ]));
}
