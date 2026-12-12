import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderSettingsPage extends StatefulWidget {
 const ReminderSettingsPage({super.key});
 @override
 State<ReminderSettingsPage> createState()=>_ReminderSettingsPageState();
}
class _ReminderSettingsPageState extends State<ReminderSettingsPage>{
 final names=['Dua','Zikir','Hatim'];
 final enabled=[false,false,false];
 final minutes=[420,720,1200];
 bool busy=true;
 @override
 void initState(){super.initState();load();}
 Future<void> load() async {
 try{final p=await SharedPreferences.getInstance();
 if(!mounted)return;
 setState((){for(int i=0;i<3;i++){enabled[i]=p.getBool('reminder_enabled_$i')??false;minutes[i]=(p.getInt('reminder_minutes_$i')??minutes[i]).clamp(0,1439).toInt();}busy=false;});}
 catch(_){if(mounted)setState(()=>busy=false);}
 }
 Future<void> save(int i,bool active,int minute) async {
 setState(()=>busy=true);
 try{final p=await SharedPreferences.getInstance();
 if(!await p.setInt('reminder_minutes_$i',minute)||!await p.setBool('reminder_enabled_$i',active))throw StateError('Save failed');
 if(mounted)setState((){enabled[i]=active;minutes[i]=minute;});}
 catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ayar kaydedilemedi.')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override
 Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Hatırlatmalar')),body:ListView(children:[
 const ListTile(subtitle:Text('Saat tercihleri cihazda saklanır. Bildirim gönderimi henüz etkin değildir.')),
 for(int i=0;i<3;i++)...[
 SwitchListTile(title:Text(names[i]),value:enabled[i],onChanged:busy?null:(v)=>save(i,v,minutes[i])),
 ListTile(title:const Text('Hatırlatma saati'),trailing:Text(TimeOfDay(hour:minutes[i]~/60,minute:minutes[i]%60).format(context)),onTap:busy?null:()async{final t=await showTimePicker(context:context,initialTime:TimeOfDay(hour:minutes[i]~/60,minute:minutes[i]%60));if(t!=null&&mounted)await save(i,enabled[i],t.hour*60+t.minute);}),
 const Divider(),
 ]]));
}
