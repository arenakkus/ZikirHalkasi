import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LegalAdminPage extends StatefulWidget {
 const LegalAdminPage({super.key});
 static const enabled=bool.fromEnvironment('ENABLE_LEGAL_ADMIN');
 @override State<LegalAdminPage> createState()=>_LegalAdminPageState();
}
class _LegalAdminPageState extends State<LegalAdminPage>{
 static const kinds={'kvkk':'KVKK Aydınlatma Metni','religiousData':'İbadet Verileri','privacy':'Gizlilik Politikası','terms':'Üyelik Sözleşmesi','consent':'Açık Rıza','retention':'Saklama ve Silme','community':'Topluluk Kuralları'};
 final editor=TextEditingController();
 String kind='kvkk',message='';
 bool busy=false,loaded=false,dirty=false;
 int? revision,version;
 @override void initState(){super.initState();if(LegalAdminPage.enabled)run('read');}
 @override void dispose(){editor.dispose();super.dispose();}
 Future<Map<String,dynamic>> request(String action,{bool approved=false}) async{
 final uri=Uri.tryParse(const String.fromEnvironment('LEGAL_ADMIN_API_URL'));
 final user=FirebaseAuth.instance.currentUser;
 if(!LegalAdminPage.enabled||uri==null||uri.scheme!='https'||uri.host.isEmpty||uri.userInfo.isNotEmpty||user==null||!user.emailVerified)throw StateError('Disabled');
 final claims=await user.getIdTokenResult(true);
 if(claims.claims?['admin']!=true||claims.token==null)throw StateError('Forbidden');
 final client=HttpClient()..connectionTimeout=const Duration(seconds:15);
 try{
 final req=await client.postUrl(uri).timeout(const Duration(seconds:15));
 req.followRedirects=false;
 req.headers.contentType=ContentType.json;
 req.headers.set(HttpHeaders.authorizationHeader,'Bearer ${claims.token}');
 req.write(jsonEncode({'action':action,'kind':kind,'body':editor.text,'expectedUpdatedAt':revision,'reviewApproved':approved}));
 final res=await req.close().timeout(const Duration(seconds:20));
 final raw=await res.transform(utf8.decoder).join().timeout(const Duration(seconds:20));
 if(res.statusCode!=200)throw StateError('Rejected');
 return Map<String,dynamic>.from(jsonDecode(raw) as Map);
 }finally{client.close(force:true);}
 }
 Future<void> run(String action,{bool approved=false})async{
 if(busy)return;
 setState((){busy=true;message='';});
 try{
 if(action!='read')await request(action,approved:approved);
 final data=await request('read');
 if(!mounted)return;
 final draft=data['draft'] as Map?,published=data['published'] as Map?;
 editor.text=(draft?['body']??published?['body']??'') as String;
 setState((){revision=draft?['updatedAt'] as int?;version=published?['version'] as int?;loaded=true;dirty=false;message=action=='read'?'':action=='save'?'Taslak kaydedildi.':'Yeni sürüm yayınlandı.';});
 }catch(_){if(mounted)setState((){loaded=false;message='İşlem doğrulanamadı. Yeniden yükleyin.';});}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> publish()async{
 final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Yayın onayı'),content:const Text('Hukuki incelemenin tamamlandığını ve kaydedilmiş taslağın yayınlanmasını onaylıyor musunuz?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Onayla'))]));
 if(ok==true&&mounted&&!dirty&&loaded)await run('publish',approved:true);
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Hukuki belge yönetimi')),body:ListView(padding:const EdgeInsets.all(16),children:[
 if(!LegalAdminPage.enabled)const Text('Yönetim bağlantısı henüz etkin değil.'),
 DropdownButton<String>(value:kind,isExpanded:true,items:kinds.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:busy||dirty||!LegalAdminPage.enabled?null:(v){if(v==null)return;setState((){kind=v;loaded=false;editor.clear();revision=null;version=null;});run('read');}),
 Text(version==null?'Yayınlanmış sürüm yok':'Yayınlanmış sürüm: $version'),
 TextField(controller:editor,enabled:loaded&&!busy,maxLines:16,maxLength:60000,onChanged:(_)=>setState(()=>dirty=true),decoration:const InputDecoration(labelText:'Belge taslağı',border:OutlineInputBorder())),
 FilledButton(onPressed:loaded&&!busy&&dirty?()=>run('save'):null,child:const Text('Taslak kaydet')),
 OutlinedButton(onPressed:loaded&&!busy&&!dirty&&revision!=null?publish:null,child:const Text('Yeni sürümü yayınla')),
 TextButton(onPressed:busy||dirty||!LegalAdminPage.enabled?null:()=>run('read'),child:const Text('Yeniden yükle')),
 if(busy)const LinearProgressIndicator(),
 Text(message)
 ]));
}
