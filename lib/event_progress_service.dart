import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';

class EventProgressService {
 static const enabled=bool.fromEnvironment('ENABLE_LIVE_EVENTS',defaultValue:false);
 static const endpoint=String.fromEnvironment('EVENT_API_URL');
 Future<Map<String,dynamic>> read(String eventId)=>_request({'action':'read','eventId':eventId});
 Future<Map<String,dynamic>> update(String eventId,Map<String,dynamic> command)=>_request({'action':'update','eventId':eventId,'command':command});
 Future<Map<String,dynamic>> _request(Map<String,dynamic> body) async {
 final uri=Uri.tryParse(endpoint);
 if(!enabled||uri==null||uri.scheme!='https'||uri.host.isEmpty||uri.userInfo.isNotEmpty)throw StateError('Canlı etkinlik bağlantısı kapalı.');
 final user=FirebaseAuth.instance.currentUser;
 if(user==null||!user.emailVerified)throw StateError('Doğrulanmış üyelik gerekli.');
 final token=await user.getIdToken();
 if(token==null)throw StateError('Oturum doğrulanamadı.');
 final client=HttpClient()..connectionTimeout=const Duration(seconds:10);
 try{
 final req=await client.postUrl(uri).timeout(const Duration(seconds:10));
 req.followRedirects=false;
 req.headers.contentType=ContentType.json;
 req.headers.set(HttpHeaders.authorizationHeader,'Bearer $token');
 req.write(jsonEncode(body));
 final res=await req.close().timeout(const Duration(seconds:15));
 if(res.statusCode!=200)throw StateError('Etkinlik işlemi tamamlanamadı.');
 final raw=await res.transform(utf8.decoder).join().timeout(const Duration(seconds:15));
 return Map<String,dynamic>.from(jsonDecode(raw) as Map);
 }finally{client.close(force:true);}
 }
}
