import 'package:flutter/material.dart';
import 'profile_service.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
 final uid=FirebaseAuth.instance.currentUser?.uid;
 String? photo;
 bool get sameAccount=>uid!=null&&FirebaseAuth.instance.currentUser?.uid==uid;
 String get photoKey=>'account_avatar_v1_$uid';
 Future<void> changePhoto(bool remove) async{
 if(busy||!sameAccount)return;
 setState(()=>busy=true);
 try{
 final prefs=await SharedPreferences.getInstance();
 String? encoded;
 if(!remove){
 final file=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:512,maxHeight:512,imageQuality:75);
 if(file==null)return;
 final bytes=await file.readAsBytes();
 if(bytes.length>300000)throw StateError('Photo too large');
 encoded=base64Encode(bytes);
 }
 if(!sameAccount||!mounted)return;
 if(encoded==null){await prefs.remove(photoKey);}else{await prefs.setString(photoKey,encoded);}
 if(mounted&&sameAccount)setState(()=>photo=encoded);
 }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Fotoğraf işlemi tamamlanamadı.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override void initState(){super.initState();load();}
 @override void dispose(){nickname.dispose();super.dispose();}
 Future<void> load() async{
 if(mounted)setState((){busy=true;failed=false;});
 try{final data=await service.read();final prefs=await SharedPreferences.getInstance();if(mounted&&sameAccount){nickname.text=data?['nickname'] as String? ?? '';photo=prefs.getString(photoKey);}}
 catch(_){if(mounted)setState(()=>failed=true);}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> save() async{
 if(busy||failed||!sameAccount)return;
 setState(()=>busy=true);
 try{await service.saveNickname(nickname.text);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profil kaydedildi.')));}
 catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profil kaydedilemedi.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Hesap profilim')),body:ListView(padding:const EdgeInsets.all(24),children:[
 Center(child:CircleAvatar(radius:42,backgroundColor:const Color(0xff205b48),foregroundColor:Colors.white,foregroundImage:photo!=null&&sameAccount?MemoryImage(base64Decode(photo!)):null,child:Text(profileInitials(nickname.text),style:const TextStyle(fontSize:28)))),
 const SizedBox(height:24),
 const Text('Gerçek adınız yerine bir takma ad kullanabilirsiniz.'),
 TextField(controller:nickname,enabled:!busy&&!failed,maxLength:30,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Kullanıcı adı')),
 FilledButton(onPressed:busy||failed||nickname.text.trim().isEmpty?null:save,child:const Text('Kaydet')),
 if(busy)const Center(child:CircularProgressIndicator()),
 if(failed)TextButton(onPressed:load,child:const Text('Tekrar dene')),
 OutlinedButton(onPressed:busy||failed||!sameAccount?null:()=>changePhoto(false),child:const Text('Profil fotoğrafı seç')),
 TextButton(onPressed:busy||photo==null||!sameAccount?null:()=>changePhoto(true),child:const Text('Fotoğrafı kaldır')),
 const Text('Fotoğraf yalnızca bu cihazda saklanır; diğer üyelere gösterilmez.')
 ]));
}
