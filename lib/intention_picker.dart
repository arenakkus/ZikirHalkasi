import 'package:flutter/material.dart';

const intentionTitles = ['Ailem için dua','Eşim için dua','Çocuklarım için dua','Sağlık için dua','Hayırlı işler için dua','Genel niyet'];
class IntentionPicker extends StatelessWidget {
 const IntentionPicker({super.key,required this.value,required this.onChanged});
 final String value;
 final ValueChanged<String> onChanged;
 @override
 Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 const ListTile(leading:Icon(Icons.lock_outline),title:Text('Niyet gizliliği'),subtitle:Text('Gruptaki diğer üyeler duanızın içeriğini ve ayrıntılarını bilmeyecek, yalnızca seçtiğiniz niyet başlığını görecektir. Duanızın ayrıntılarını yazmanız gerekmez.')),
 DropdownButtonFormField<String>(value:intentionTitles.contains(value)?value:'Genel niyet',decoration:const InputDecoration(labelText:'Niyet başlığı'),items:intentionTitles.map((t)=>DropdownMenuItem(value:t,child:Text(t))).toList(),onChanged:(v){if(v!=null)onChanged(v);}),
 ]);
}
