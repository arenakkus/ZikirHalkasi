import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'event_progress_service.dart';

// One pending operation per account/event; never stores prayer text.
class PendingEventOperation {
 PendingEventOperation(this.prefs,this.uid,this.eventId);
 final SharedPreferences prefs;
 final String uid,eventId;
 String get key=>'pending_event_${Uri.encodeComponent(uid)}_${Uri.encodeComponent(eventId)}';
 bool _busy=false;
 Future<void> queueProgress(int round,int amount) async {
 if(_busy)throw StateError('İşlem devam ediyor.');
 _busy=true;
 try{
 if(prefs.containsKey(key))throw StateError('Önce bekleyen işlem tamamlanmalı.');
 if(round<0||amount<1||amount>1000)throw ArgumentError('Geçersiz katkı');
 final random=Random.secure();
 final id=List.generate(24,(_)=>random.nextInt(256).toRadixString(16).padLeft(2,'0')).join();
 if(!await prefs.setString(key,jsonEncode({'type':'progress','round':round,'amount':amount,'operationId':id})))throw StateError('İşlem saklanamadı.');
 }finally{_busy=false;}
 }
 Future<Map<String,dynamic>?> sync(EventProgressService service,String authenticatedUid) async {
 if(authenticatedUid!=uid||_busy)throw StateError('İşlem yapılamıyor.');
 _busy=true;
 try{
 final raw=prefs.getString(key);
 if(raw==null)return null;
 final result=await service.update(eventId,Map<String,dynamic>.from(jsonDecode(raw) as Map));
 await prefs.remove(key);
 return result;
 }finally{_busy=false;}
 }
}
