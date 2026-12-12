import 'package:flutter/material.dart';

class EventRestartVote extends StatelessWidget {
 const EventRestartVote({super.key,required this.total,required this.approved,required this.myVote,required this.onVote,this.busy=false});
 final int total,approved;
 final bool? myVote;
 final bool busy;
 final Future<void> Function(bool) onVote;
 @override
 Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 const Text('Etkinlik tamamlandı',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
 const Text('Yeni etkinliğe katılmak ister misiniz? Katılım isteğe bağlıdır.'),
 const SizedBox(height:12),
 LinearProgressIndicator(value:total>0?(approved/total).clamp(0.0,1.0).toDouble():0.0),
 Text('$approved / $total üye onay verdi'),
 const Text('Yeni etkinlik tüm üyeler onay verdiğinde başlatılabilir.'),
 if(myVote!=null)Text(myVote!?'Katılmayı onayladınız.':'Katılmak istemediğinizi belirttiniz.'),
 Wrap(spacing:8,children:[
 FilledButton(onPressed:busy?null:()async{await onVote(true);},child:const Text('Katılmak istiyorum')),
 OutlinedButton(onPressed:busy?null:()async{await onVote(false);},child:const Text('Şimdilik katılmayacağım')),
 ]),
 ])));
}
