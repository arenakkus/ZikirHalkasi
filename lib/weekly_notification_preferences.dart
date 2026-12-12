import 'weekly_device_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class WeeklyNotificationPreferences extends StatefulWidget {
 const WeeklyNotificationPreferences({super.key});
 @override State<WeeklyNotificationPreferences> createState()=>_WeeklyNotificationPreferencesState();
}
class _WeeklyNotificationPreferencesState extends State<WeeklyNotificationPreferences>{
 bool busy=false;
 String status='Bildirim gönderimi henüz etkin değil.';
 Future<void> request() async{
 if(busy)return;
 setState(()=>busy=true);
 try{
 final settings=await FirebaseMessaging.instance.requestPermission(alert:true,badge:true,sound:true);
 if(mounted)setState(()=>status=settings.authorizationStatus==AuthorizationStatus.authorized?'Cihaz izni verildi. Sunucu bağlantısı henüz etkin değil.':'Bildirim izni verilmedi.');
 }catch(_){if(mounted)setState(()=>status='Cihaz izni kontrol edilemedi.');}
 finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> change(bool allow) async {
 if(busy)return;
 setState(()=>busy=true);
 try{await WeeklyDeviceService().change(allow);if(mounted)setState(()=>status=allow?'Bildirim kaydı etkin.':'Bildirim kaydı kaldırıldı.');}
 catch(_){if(mounted)setState(()=>status='İşlem doğrulanamadı.');}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Bildirim tercihleri')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Haftalık hatırlatmalar isteğe bağlıdır. Bildirimlerde özel niyet veya görev ayrıntıları gösterilmez.'),
 const SizedBox(height:16),
 Text(status),
 FilledButton(onPressed:busy?null:request,child:const Text('Cihaz bildirim iznini kontrol et')),
 if(WeeklyDeviceService.enabled)...[
 FilledButton(onPressed:busy?null:()=>change(true),child:const Text('Bildirimleri etkinleştir')),
 OutlinedButton(onPressed:busy?null:()=>change(false),child:const Text('Bildirimleri kapat')),
 ],
 const Text('Cihaz iznini Android uygulama ayarlarından istediğiniz zaman değiştirebilirsiniz.'),
 ]));
}
