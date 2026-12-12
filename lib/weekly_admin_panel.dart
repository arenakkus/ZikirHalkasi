import 'package:flutter/material.dart';

class WeeklyAdminPanel extends StatelessWidget {
 const WeeklyAdminPanel({super.key,required this.accepted,required this.pending,required this.declined,required this.hatims,required this.zikrDone,required this.zikrTarget,required this.outstanding,required this.requests,this.onRequests,this.onAssign,this.onPrayer,this.onZikrPrayer,this.onRestart,required this.cycleFinished});
 final int accepted,pending,declined,zikrDone,zikrTarget,outstanding,requests;
 final List<({String name,String title,int completed,bool prayerRecorded})> hatims;
 final bool cycleFinished;
 final VoidCallback? onRequests,onAssign,onRestart,onZikrPrayer;
 final void Function(int index)? onPrayer;
 @override Widget build(BuildContext context){
 return Scaffold(appBar:AppBar(title:const Text('Haftalık grup yönetimi')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Pazar: görev dağıtımı • Cuma: kontrol • Cumartesi: son gün'),
 Card(child:Column(children:[
 ListTile(title:const Text('Katılım onayları'),subtitle:Text('Katılan: $accepted • Bekleyen: $pending • Katılmayan: $declined')),
 ListTile(title:const Text('Katılım talepleri'),trailing:Text('$requests'),onTap:onRequests),
 ListTile(title:const Text('Eksik görevler'),trailing:Text('$outstanding')),
 ])),
 const SizedBox(height:12),
 Text('Hatimler',style:Theme.of(context).textTheme.titleLarge),
 for(var i=0;i<hatims.length;i++)Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(hatims[i].name),Text(hatims[i].title),
 LinearProgressIndicator(value:(hatims[i].completed/30).clamp(0.0,1.0).toDouble()),
 Text('${hatims[i].completed}/30 cüz'),
 if(hatims[i].prayerRecorded)const Text('Dua kaydedildi') else if(hatims[i].completed==30)OutlinedButton(onPressed:onPrayer==null?null:()=>onPrayer!(i),child:const Text('Dua yapıldığını kaydet')),
 ]))),
 if(zikrTarget>0)Card(child:ListTile(title:const Text('Zikir hedefi'),subtitle:LinearProgressIndicator(value:(zikrDone/zikrTarget).clamp(0.0,1.0).toDouble()),trailing:Text('$zikrDone/$zikrTarget'))),
 if(zikrTarget>0&&onZikrPrayer!=null)OutlinedButton(onPressed:onZikrPrayer,child:const Text('Zikir duası yapıldığını kaydet')),
 OutlinedButton(onPressed:onAssign,child:const Text('İstisnai görev ataması')),
 if(cycleFinished)FilledButton(onPressed:onRestart,child:const Text('Yeni niyet döngüsü başlat')),
 const Text('Yalnızca paylaşılmasına izin verilen niyet başlıkları gösterilir.'),
 ]));}
}
