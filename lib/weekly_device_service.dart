import 'package:firebase_messaging/firebase_messaging.dart';
import 'weekly_api.dart';

class WeeklyDeviceService {
 static const enabled=bool.fromEnvironment('ENABLE_NOTIFICATION_DEVICES');
 Future<void> change(bool allow) async {
 if(!enabled||!WeeklyApi.enabled)throw StateError('Bildirim bağlantısı kapalı.');
 final messaging=FirebaseMessaging.instance;
 if(allow){
 final permission=await messaging.requestPermission();
 if(permission.authorizationStatus!=AuthorizationStatus.authorized)throw StateError('İzin gerekli.');
 }
 final token=await messaging.getToken();
 if(token==null)throw StateError('Cihaz doğrulanamadı.');
 final result=await WeeklyApi().submit('','',{'type':'notificationDevice','token':token,'enabled':allow});
 if(result['enabled']!=allow)throw StateError('İşlem doğrulanamadı.');
 if(!allow){await messaging.setAutoInitEnabled(false);await messaging.deleteToken();}
 }
}
