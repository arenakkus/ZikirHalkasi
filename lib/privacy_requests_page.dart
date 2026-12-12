import 'account_local_cleanup.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PrivacyRequestsPage extends StatefulWidget {
 const PrivacyRequestsPage({super.key});
 static const enabled=bool.fromEnvironment('ENABLE_PRIVACY_REQUESTS');
 @override State<PrivacyRequestsPage> createState()=>_PrivacyRequestsPageState();
}
class _PrivacyRequestsPageState extends State<PrivacyRequestsPage>{
 final uid=FirebaseAuth.instance.currentUser?.uid;
 final statuses=<String,String>{};
 static const kinds={'accessData':'Kişisel verilerime erişim talebi','withdrawConsent':'Açık rızamı geri çekme talebi','deleteAccount':'Hesabımı silme talebi'};
 bool busy=false;
 String message='';
 Future<String> call(String kind,String action)async{
 final uri=Uri.tryParse(const String.fromEnvironment('PRIVACY_REQUEST_API_URL'));
 final user=FirebaseAuth.instance.currentUser;
 if(!PrivacyRequestsPage.enabled||uri==null||uri.scheme!='https'||uri.host.isEmpty||uri.userInfo.isNotEmpty||user==null||user.uid!=uid)throw StateError('Unavailable');
 final token=await user.getIdToken(true);
 if(token==null)throw StateError('Unauthorized');
 final client=HttpClient()..connectionTimeout=const Duration(seconds:15);
 try{
 final req=await client.postUrl(uri).timeout(const Duration(seconds:15));
 req.followRedirects=false;
 req.headers.contentType=ContentType.json;
 req.headers.set(HttpHeaders.authorizationHeader,'Bearer $token');
 req.write(jsonEncode({'kind':kind,'action':action}));
 final res=await req.close().timeout(const Duration(seconds:20));
 final raw=await res.transform(utf8.decoder).join().timeout(const Duration(seconds:20));
 if(res.statusCode!=200||FirebaseAuth.instance.currentUser?.uid!=uid)throw StateError('Rejected');
 return (jsonDecode(raw) as Map)['status'] as String;
 }finally{client.close(force:true);}
 }
 @override void initState(){super.initState();if(PrivacyRequestsPage.enabled)refresh();}
 Future<void> refresh()async{
 if(busy)return;
 setState(()=>busy=true);
 try{for(final kind in kinds.keys){final status=await call(kind,'status');if(mounted)setState(()=>statuses[kind]=status);}}
 catch(_){if(mounted)setState(()=>message='Talep durumları alınamadı.');}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> submit(String kind)async{
 if(busy)return;
 final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(kinds[kind]!),content:const Text('Bu işlem bir talep oluşturur. Talebin alınması, işlemin tamamlandığı anlamına gelmez.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Talep oluştur'))]));
 if(confirmed!=true||!mounted||busy)return;
 setState((){busy=true;message='';});
 try{final status=await call(kind,'request');if(mounted)setState(()=>statuses[kind]=status);}
 catch(_){if(mounted)setState(()=>message='Talep doğrulanamadı. Hesap silme için yeniden giriş gerekebilir.');}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> clearLocalAvatar() async {
 if(busy||uid==null||FirebaseAuth.instance.currentUser?.uid!=uid)return;
 final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Yerel profil fotoğrafını kaldır'),content:const Text('Yalnızca bu hesabın bu cihazda saklanan profil fotoğrafı kaldırılır. Galerinizdeki orijinal fotoğraf silinmez.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Kaldır'))]));
 if(confirmed!=true||!mounted||busy||FirebaseAuth.instance.currentUser?.uid!=uid)return;
 setState(()=>busy=true);
 try{await AccountLocalCleanup.removeAccountData(uid!);if(mounted)setState(()=>message='Yerel profil fotoğrafı kaldırıldı.');}
 catch(_){if(mounted)setState(()=>message='Yerel profil fotoğrafı kaldırılamadı.');}
 finally{if(mounted)setState(()=>busy=false);}
 }
 String label(String? s)=>switch(s){'pending'=>'Talep alındı','processing'=>'İşleniyor','completed'=>'Tamamlandı','none'=>'Talep yok',_=>'Durum doğrulanmadı'};
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Kişisel veri yönetimi')),body:ListView(padding:const EdgeInsets.all(16),children:[
 if(!PrivacyRequestsPage.enabled)const Text('Talep sistemi henüz etkin değil.'),
 for(final entry in kinds.entries)ListTile(title:Text(entry.value),subtitle:Text(label(statuses[entry.key])),onTap:busy||!PrivacyRequestsPage.enabled||['pending','processing'].contains(statuses[entry.key])?null:()=>submit(entry.key)),
 if(uid!=null)ListTile(title:const Text('Bu cihazdaki hesap fotoğrafını kaldır'),onTap:busy?null:clearLocalAvatar),
 if(busy)const LinearProgressIndicator(),
 Text(message),
 TextButton(onPressed:busy||!PrivacyRequestsPage.enabled?null:refresh,child:const Text('Durumu yenile'))
 ]));
}
