import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LegalUserPage extends StatefulWidget {
 const LegalUserPage({super.key,this.reviewOnly=false});
 final bool reviewOnly;
 static const enabled=bool.fromEnvironment('ENABLE_LEGAL_USER');
 @override State<LegalUserPage> createState()=>_LegalUserPageState();
}
class _LegalUserPageState extends State<LegalUserPage>{
 static const titles={'kvkk':'KVKK Aydınlatma Metni','religiousData':'İbadet Verileri','privacy':'Gizlilik Politikası','terms':'Üyelik Sözleşmesi','community':'Topluluk Kuralları','retention':'Saklama ve Silme'};
 final uid=FirebaseAuth.instance.currentUser?.uid;
 bool busy=false;
 String message='';
 List<dynamic> documents=[];
 Future<Map<String,dynamic>> call(Map<String,dynamic> data)async{
 final uri=Uri.tryParse(const String.fromEnvironment('LEGAL_USER_API_URL'));
 final user=FirebaseAuth.instance.currentUser;
 if(!LegalUserPage.enabled||uri==null||uri.scheme!='https'||uri.host.isEmpty||uri.userInfo.isNotEmpty||user==null||user.uid!=uid||!user.emailVerified)throw StateError('Unavailable');
 final token=await user.getIdToken();
 if(token==null)throw StateError('Unauthorized');
 final client=HttpClient()..connectionTimeout=const Duration(seconds:15);
 try{
 final req=await client.postUrl(uri).timeout(const Duration(seconds:15));
 req.followRedirects=false;
 req.headers.contentType=ContentType.json;
 req.headers.set(HttpHeaders.authorizationHeader,'Bearer $token');
 req.write(jsonEncode(data));
 final res=await req.close().timeout(const Duration(seconds:20));
 final raw=await res.transform(utf8.decoder).join().timeout(const Duration(seconds:20));
 if(res.statusCode!=200||FirebaseAuth.instance.currentUser?.uid!=uid)throw StateError('Rejected');
 return Map<String,dynamic>.from(jsonDecode(raw) as Map);
 }finally{client.close(force:true);}
 }
 @override void initState(){super.initState();if(LegalUserPage.enabled)load();}
 Future<void> load()async{
 if(busy)return;
 setState((){busy=true;message='';});
 try{final result=await call({'action':'status'});if(mounted){final items=result['documents'] as List;setState(()=>documents=items);if(widget.reviewOnly&&items.isNotEmpty&&items.every((item)=>item['available']==true&&item['recorded']==true)){Navigator.of(context).pop();}}}
 catch(_){if(mounted)setState((){documents=[];message='Belgeler alınamadı.';});}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> open(Map item)async{
 if(busy)return;
 setState(()=>busy=true);
 try{
 final doc=await call({'action':'document','kind':item['kind']});
 if(!mounted)return;
 final accepted=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(titles[item['kind']]??'Belge'),content:SizedBox(width:480,child:SingleChildScrollView(child:Text('Sürüm: ${doc['version']}\n\n${doc['body']}'))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Kapat')),if(item['recorded']!=true||item['version']!=doc['version'])FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(item['action']=='accept'?'Kabul ediyorum':'Okudum'))]));
 if(accepted==true&&mounted)await call({'action':'acknowledge','kind':item['kind'],'version':doc['version'],'acknowledgement':item['action']});
 }catch(_){if(mounted)setState(()=>message='İşlem tamamlanamadı.');}
 finally{if(mounted)setState(()=>busy=false);}
 if(mounted)await load();
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Hukuki belgeler')),body:ListView(padding:const EdgeInsets.all(16),children:[
 if(!LegalUserPage.enabled)const Text('Belge bağlantısı henüz etkin değil.'),
 for(final item in documents)ListTile(title:Text(titles[item['kind']]??'Belge'),subtitle:Text(item['available']!=true?'Henüz yayınlanmadı':item['recorded']==true?'Güncel sürüm kaydedildi':'İnceleme bekleniyor'),trailing:Icon(item['recorded']==true?Icons.check_circle_outline:Icons.description_outlined),onTap:busy||item['available']!=true?null:()=>open(item as Map)),
 if(busy)const LinearProgressIndicator(),
 Text(message),
 TextButton(onPressed:busy||!LegalUserPage.enabled?null:load,child:const Text('Yenile'))
 ]));
}
