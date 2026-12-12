import 'weekly_my_groups_page.dart';
import 'weekly_api.dart';
import 'weekly_directory_page.dart';
import 'rotating_event_preview.dart';
import 'weekly_group_preview.dart';
import 'reminder_settings_page.dart';
import 'private_prayer_page.dart';
import 'media_admin_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
bool firebaseReady=false;
void main() async { WidgetsFlutterBinding.ensureInitialized(); try { if (const String.fromEnvironment('FIREBASE_API_KEY').isEmpty) throw StateError('Missing Firebase configuration'); await Firebase.initializeApp(options: const FirebaseOptions(apiKey: String.fromEnvironment('FIREBASE_API_KEY'), appId: '1:372231255460:android:740fe5abf9c4ee8048fd31', messagingSenderId: '372231255460', projectId: 'zikirhalkasi-56ef8', storageBucket: 'zikirhalkasi-56ef8.firebasestorage.app')); firebaseReady=true; } catch (_) { firebaseReady=false; } final p=await SharedPreferences.getInstance(); runApp(App(p)); }
class App extends StatefulWidget { final SharedPreferences prefs; const App(this.prefs,{super.key}); @override State<App> createState()=>_AppState(); }
class _AppState extends State<App>{
 final nav=GlobalKey<NavigatorState>();
 String? avatarPhoto; bool introDone=false; bool readNotice=false; bool acceptRules=false; String draftNick='';
 int tab=0,count=0; String name='Misafir'; List<dynamic> groups=[], intentions=[], posts=[]; List<int> parts=List.filled(30,0); int assigned=0,done=0; bool dark=false; bool savedOnly=false; List<dynamic> reports=[]; final Set<int> selectedParts={}; final picker=ImagePicker();
 @override void initState(){super.initState(); avatarPhoto=widget.prefs.getString('avatar_photo'); introDone=widget.prefs.getString('intro_version')==privacyVersion; final raw=widget.prefs.getString('state'); if(raw!=null){try{final d=jsonDecode(raw); name=d['name']; groups=d['groups']; intentions=d['intentions']; posts=(d['posts'] as List).map((p)=>p is String?{'text':p,'time':DateTime.now().millisecondsSinceEpoch,'author':name}:p).toList(); parts=List<int>.from(d['parts']); count=d['count']; assigned=d['assigned']; done=d['done']; dark=d['dark']??false; reports=d['reports']??[];}catch(_){}}}
 void update(VoidCallback f){setState(f); pageRefresh?.call();widget.prefs.setString('state',jsonEncode({'name':name,'groups':groups,'intentions':intentions,'posts':posts,'parts':parts,'count':count,'assigned':assigned,'done':done,'dark':dark,'reports':reports}));}
 Future<String?> ask(String title,{String hint=''}) async {String v='';return showDialog<String>(context:nav.currentContext!,builder:(c)=>AlertDialog(title:Text(title),content:TextField(autofocus:true,maxLength:500,decoration:InputDecoration(hintText:hint),onChanged:(s)=>v=s),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(c,v.trim()),child:const Text('Kaydet'))]));}
 Future<void> group() async {final n=await ask('Grup adı');if(n==null||n.isEmpty||!mounted)return;bool hatim=false;bool isPrivate=true;int target=1000;final config=await showDialog<Map<String,dynamic>>(context:nav.currentContext!,builder:(c)=>StatefulBuilder(builder:(c,refresh)=>AlertDialog(title:const Text('Halka ayarları'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Yerel deneme: grup bilgileri paylaşılmaz.'),SwitchListTile(title:const Text('Gizli grup'),subtitle:Text(isPrivate?'Davet koduyla katılım':'Herkese açık, doğrudan katılım'),value:isPrivate,onChanged:(v)=>refresh(()=>isPrivate=v)),SwitchListTile(title:const Text('Hatim halkası'),value:hatim,onChanged:(v)=>refresh(()=>hatim=v)),const Text('Her tamamlanan hatim veya zikir hedefi bir niyete ayrılır.'),const Text('Pazar başlangıç • Cuma kontrol • Cumartesi son gün'),if(!hatim)TextFormField(initialValue:'1000',keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Niyet başına zikir hedefi'),onChanged:(v)=>refresh(()=>target=int.tryParse(v)??0)),if(hatim)const Text('Her hatim 30 farklı cüzden oluşur. Eksik cüzler sonraki haftaya devreder.'),const Text('Üyeler yalnızca niyet başlığını görür, dua ayrıntılarını göremez.') ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Vazgeç')),FilledButton(onPressed:!hatim&&(target<1||target>1000000)?null:()=>Navigator.pop(c,{'name':n,'private':isPrivate,'kind':hatim?'hatim':'zikr','peoplePerRound':1,'target':hatim?30:target}),child:const Text('Oluştur'))])));if(config==null||!mounted)return;if(WeeklyApi.enabled){await weeklyGroupCommand({'type':'createGroup','name':config['name'],'kind':config['kind'],'target':config['target'],'isPrivate':config['private']});}else{update(()=>groups.add(config));}}
 Widget panel(String title,Widget child)=>Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(title,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:12),child])));
 Widget action(String s,VoidCallback f)=>FilledButton(onPressed:f,child:Text(s));
 Widget home()=>Column(children:[Container(width:double.infinity,padding:const EdgeInsets.all(24),margin:const EdgeInsets.only(bottom:12),decoration:BoxDecoration(color:const Color(0xff205b48),borderRadius:BorderRadius.circular(22),border:Border.all(color:const Color(0xffd8be80))),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('GÜNÜN AYETİ',style:TextStyle(color:Color(0xffe8d6a6),fontWeight:FontWeight.bold)),SizedBox(height:12),Text('Kalpler ancak Allah’ı anmakla huzur bulur.',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w600)),SizedBox(height:10),Text('Ra’d 13:28 — anlam aktarımı',style:TextStyle(color:Color(0xffe8d6a6)))])),GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),childAspectRatio:1.35,crossAxisSpacing:10,mainAxisSpacing:10,children:[
 tile('Zikir Halkaları','Birlikte Allah’ı analım',Icons.fingerprint,zikr),tile('Hatim Halkaları','Birlikte Kur’an okuyalım',Icons.menu_book,hatim),tile('Dua Talepleri','Birbirimize dua edelim',Icons.favorite_border,prayers),tile('Gruplarım','Manevi topluluklarım',Icons.groups,groupPage),tile('Dijital Tesbih','Kişisel zikir sayacım',Icons.touch_app,tesbih),tile('Dini Paylaşımlar','Gönül dostlarıyla paylaş',Icons.forum_outlined,social)]),const SizedBox(height:12),panel('Reklam alanı',const Center(child:Text('Reklam önizleme alanı')))]);
 Widget prayers()=>panel('Niyetler',Column(children:[const Text('Yalnızca kendi niyetinizi, kişisel bilgi vermeden ekleyin.'),...intentions.map((n)=>ListTile(leading:const Icon(Icons.favorite_border),title:Text(n.toString()))),action('Niyet ekle',()async{final n=await ask('Niyetiniz',hint:'Örn. hayırlı bir iş');if(n!=null&&n.isNotEmpty)update(()=>intentions.add(n));})]));
 Widget groupPage()=>panel('Halkalarım',Column(children:[if(WeeklyApi.enabled)action('Sunucudaki halkalarım',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const WeeklyMyGroupsPage()))),...groups.map((g)=>ListTile(leading:Icon(g['private']?Icons.lock:Icons.groups),title:Text(g['name']),subtitle:Text(g['kind']=='hatim'?'Hatim • Haftalık':'Zikir • Haftalık'),trailing:const Icon(Icons.chevron_right),onTap:()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>WeeklyGroupPreview(isPrivate:g['private']!=false,name:g['name'] as String,hatim:g['kind']=='hatim',target:g['target'] as int? ??1000))))),action('Grup oluştur',group)]));
 Widget tile(String title,String subtitle,IconData icon,Widget Function() page)=>Card(child:InkWell(borderRadius:BorderRadius.circular(18),onTap:()=>openPage(title,page),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:const Color(0xff328165),size:28),const SizedBox(height:5),Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15)),Flexible(child:Text(subtitle,style:const TextStyle(fontSize:11)))]))));
 VoidCallback? pageRefresh;
 void openPage(String title,Widget Function() page){final previous=pageRefresh;nav.currentState!.push(MaterialPageRoute<void>(builder:(c)=>StatefulBuilder(builder:(c,refresh){pageRefresh=(){if(c.mounted)refresh((){});};return Scaffold(appBar:AppBar(title:Text(title)),body:ListView(padding:const EdgeInsets.all(12),children:[page()]));}))).whenComplete(()=>pageRefresh=previous);}
 Widget tesbih()=>panel('Dijital tesbih',Column(children:[Text('$count',style:const TextStyle(fontSize:60)),action('Zikir say',()=>update(()=>count++)),TextButton(onPressed:()=>update(()=>count=0),child:const Text('Sıfırla'))]));
 Widget createPage()=>Column(children:[panel('Halka oluştur',Column(children:[action('Zikir halkası',()=>openPage('Zikir halkası',zikr)),action('Hatim halkası',()=>openPage('Hatim halkası',hatim)),action('Grup oluştur',group)])),action('Yeni gönderi',()=>compose())]);
 Widget friends()=>panel('Arkadaşlar',const Text('Arkadaşlık sistemi sunucu bağlantısı eklendiğinde kullanılabilecek.'));
 Widget zikr()=>Column(children:[panel('Zikir halkası • örnek',Column(children:[const Text('Lâ ilâhe illallah'),Text('$done / 70000',style:const TextStyle(fontSize:26)),LinearProgressIndicator(value:done/70000),Text('Üstlenilen: $assigned • Kalan göreviniz: ${assigned-done}'),Wrap(spacing:8,children:[for(final n in [100,200,500,1000,2000]) OutlinedButton(onPressed:assigned+n>70000?null:()=>update(()=>assigned+=n),child:Text('+$n al'))]),OutlinedButton(onPressed:adjustZikr,child:const Text('Üstlenilen sayıyı düzenle')),FilledButton(onPressed:done<assigned?()=>update(()=>done=assigned):null,child:const Text('Üstlendiğim zikri tamamladım'))])),panel('Kişisel tesbih',Column(children:[Text('$count',style:const TextStyle(fontSize:60)),action('Zikir say',()=>update(()=>count++)),TextButton(onPressed:()=>update(()=>count=0),child:const Text('Sıfırla'))]))]);
 Future<void> adjustZikr() async {final v=await ask('Yeni toplam zikir sayısı',hint:'$assigned (en az $done)');if(v==null||!mounted)return;final n=int.tryParse(v);if(n==null||n<done||n>70000){ScaffoldMessenger.of(nav.currentContext!).showSnackBar(SnackBar(content:Text('$done ile 70000 arasında sayı girin.')));return;}update(()=>assigned=n);}
 Future<void> report(Map p) async {final reason=await showDialog<String>(context:nav.currentContext!,builder:(c)=>SimpleDialog(title:const Text('Şikayet nedeni'),children:[for(final r in ['Taciz veya zorbalık','Spam','Uygunsuz içerik','Kişisel bilgi paylaşımı','Diğer']) SimpleDialogOption(onPressed:()=>Navigator.pop(c,r),child:Text(r))]));if(reason==null||!mounted)return;update(()=>reports.add({'target':p['time'],'reason':reason,'date':DateTime.now().toIso8601String()}));ScaffoldMessenger.of(nav.currentContext!).showSnackBar(const SnackBar(content:Text('Şikayet taslağı cihazda kaydedildi. Henüz sunucuya gönderilmiyor.')));}
 Future<void> react(Map p) async {final r=await showDialog<String>(context:nav.currentContext!,builder:(c)=>SimpleDialog(title:const Text('Tepki bırak'),children:[Wrap(alignment:WrapAlignment.center,children:[for(final e in ['❤️','👍','🤲','😊','😢','😮']) TextButton(onPressed:()=>Navigator.pop(c,e),child:Text(e,style:const TextStyle(fontSize:28))),TextButton(onPressed:()=>Navigator.pop(c,''),child:const Text('Kaldır'))])]));if(r!=null&&mounted)update((){p['reaction']=r;p['liked']=r.isNotEmpty;});}
 Widget photoFrame(String photo,{bool black=false,bool rounded=true})=>ClipRRect(borderRadius:BorderRadius.circular(rounded?14:0),child:AspectRatio(aspectRatio:1,child:ColoredBox(color:black?Colors.black:const Color(0xffe8e9e4),child:Image.memory(base64Decode(photo),width:double.infinity,fit:BoxFit.contain,errorBuilder:(c,e,st)=>const Center(child:Text('Görsel okunamadı'))))));
 void viewPhoto(String photo){nav.currentState!.push(MaterialPageRoute<void>(builder:(c)=>Scaffold(backgroundColor:Colors.black,appBar:AppBar(backgroundColor:Colors.black,foregroundColor:Colors.white,title:const Text('Fotoğraf')),body:SafeArea(child:InteractiveViewer(minScale:1,maxScale:5,child:Center(child:Image.memory(base64Decode(photo),width:double.infinity,fit:BoxFit.contain)))))));}
 void viewStory(Map p){
 nav.currentState!.push(MaterialPageRoute<void>(builder:(c)=>Scaffold(
 backgroundColor:Colors.black,
 appBar:AppBar(backgroundColor:Colors.black,foregroundColor:Colors.white,title:Row(children:[avatar(p['author']?.toString()??name),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p['author']?.toString()??name),const Text('Durum',style:TextStyle(fontSize:12))]))]),actions:[PopupMenuButton<String>(onSelected:(v){Navigator.pop(c);if(v=='delete')removePost(p);},itemBuilder:(c)=>const [PopupMenuItem(value:'delete',child:Text('Sil')),PopupMenuItem(value:'close',child:Text('Kapat'))])]),
 body:SafeArea(child:Column(children:[
 const Padding(padding:EdgeInsets.symmetric(horizontal:4),child:LinearProgressIndicator(value:1,color:Colors.white,backgroundColor:Colors.grey,minHeight:2)),
 Expanded(child:LayoutBuilder(builder:(c,limits)=>Center(child:p['photo']==null?const SizedBox():SizedBox(width:limits.maxWidth,height:limits.maxHeight<limits.maxWidth?limits.maxHeight:limits.maxWidth,child:GestureDetector(onTap:()=>viewPhoto(p['photo'] as String),child:Image.memory(base64Decode(p['photo'] as String),fit:BoxFit.contain)))))),
 if((p['text']??'')!='')Container(width:double.infinity,color:const Color(0xff101416),padding:const EdgeInsets.all(16),child:ConstrainedBox(constraints:const BoxConstraints(maxHeight:120),child:SingleChildScrollView(child:Text(p['text'].toString(),style:const TextStyle(color:Colors.white,fontSize:18),textAlign:TextAlign.center))))
 ])))));
 }
 Widget hatim()=>panel('Hatim halkası',Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[for(final entry in [('Okunan',2),('Üstlenilen',1),('Boş',0)]) Column(children:[Text(entry.$1),Text('${parts.where((p)=>p==entry.$2).length}',style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold))])]),const SizedBox(height:12),LinearProgressIndicator(value:parts.where((p)=>p==2).length/30),const SizedBox(height:12),const Text('Boş cüzleri seçip üstlenebilirsiniz.'),GridView.count(crossAxisCount:6,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),children:List.generate(30,(i)=>Padding(padding:const EdgeInsets.all(3),child:OutlinedButton(style:OutlinedButton.styleFrom(padding:EdgeInsets.zero,backgroundColor:parts[i]==2?const Color(0xff205b48):parts[i]==1?const Color(0xffe9d5a6):selectedParts.contains(i)?const Color(0xffa9cdbd):const Color(0xffeeeeea),foregroundColor:parts[i]==2?Colors.white:const Color(0xff205b48),side:BorderSide(color:selectedParts.contains(i)?const Color(0xff205b48):Colors.transparent,width:2)),onPressed:parts[i]!=0?null:()=>update(()=>selectedParts.contains(i)?selectedParts.remove(i):selectedParts.add(i)),child:Text('${i+1}'))))),const Text('Yeşil: okundu • Altın: üstlenildi • Gri: boş'),FilledButton(onPressed:selectedParts.isEmpty?null:()=>update((){for(final i in selectedParts){parts[i]=1;}selectedParts.clear();}),child:Text('${selectedParts.length} cüzü üstlen')),OutlinedButton(onPressed:parts.contains(1)?()=>update((){for(var i=0;i<30;i++){if(parts[i]==1)parts[i]=2;}}):null,child:const Text('Üstlendiğim cüzleri okudum')),if(parts.every((p)=>p==2))const Text('Hatim tamamlandı. Allah’ım okumalarımızı kabul eyle.')]));
 Future<String?> pickPhoto() async {try{final file=await picker.pickImage(source:ImageSource.gallery,maxWidth:1000,maxHeight:1000,imageQuality:65);if(file==null)return null;final bytes=await file.readAsBytes();if(bytes.length<=1000000)return base64Encode(bytes);}catch(_){}return null;}
 Future<void> compose({Map? existing,Map? quote,bool story=false}) async {
 String body=existing?['text']?.toString()??'', audience=existing?['audience']?.toString()??'Arkadaşlarım',tags=existing?['tags']?.toString()??'',mentions=existing?['mentions']?.toString()??''; String? photo=existing?['photo'] as String?;
 if(story){photo=await pickPhoto();if(photo==null||!mounted)return;}
 final result=await nav.currentState!.push<Map>(MaterialPageRoute(builder:(c)=>StatefulBuilder(builder:(c,refresh)=>Scaffold(appBar:AppBar(title:Text(story?'Durum paylaş':existing!=null?'Düzenle':'Yeni gönderi'),actions:[TextButton(onPressed:(){if(body.trim().isEmpty&&photo==null&&quote==null)return;Navigator.pop(c,{'text':body.trim(),'photo':photo,'audience':audience,'tags':tags,'mentions':mentions});},child:const Text('Paylaş',style:TextStyle(color:Colors.white)))]),body:SafeArea(child:Column(children:[if(!story)Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:DropdownButton<String>(isExpanded:true,value:audience,items:['Herkes','Grubumdakiler','Arkadaşlarım'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>refresh(()=>audience=v!))),Expanded(child:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[if(!story)TextFormField(initialValue:body,autofocus:true,minLines:6,maxLines:12,maxLength:1500,onChanged:(v)=>body=v,decoration:const InputDecoration(hintText:'Düşünceni paylaş...')),if(quote!=null)Text('Alıntı: ${quote['text']}'),if(photo!=null)photoFrame(photo!,black:story),if(!story)Row(children:[TextButton.icon(onPressed:()async{final p=await pickPhoto();if(p!=null&&c.mounted)refresh(()=>photo=p);},icon:const Icon(Icons.image_outlined),label:const Text('Resim ekle')),if(photo!=null)TextButton(onPressed:()=>refresh(()=>photo=null),child:const Text('Kaldır'))])]))),if(story)Padding(padding:const EdgeInsets.all(12),child:TextFormField(initialValue:body,maxLines:3,minLines:1,onChanged:(v)=>body=v,decoration:const InputDecoration(hintText:'Açıklama ekle / düşünceni paylaş'))),if(!story)Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:4),child:Column(children:[TextFormField(initialValue:mentions,onChanged:(v)=>mentions=v,decoration:const InputDecoration(prefixIcon:Icon(Icons.alternate_email),hintText:'Kişi etiketi (taslak)')),TextFormField(initialValue:tags,onChanged:(v)=>tags=v,decoration:const InputDecoration(prefixIcon:Icon(Icons.tag),hintText:'Etiketler #'))]))]))))));
 if(result==null||!mounted)return;
 update((){if(existing!=null){existing.addAll(result);}else{posts.insert(0,{...result,'author':name,'time':DateTime.now().millisecondsSinceEpoch,'story':story,'quote':quote?['text'],'liked':false,'saved':false,'pinned':false,'comments':<String>[]});}});
 }
 bool activeStory(Map p)=>p['story']==true&&DateTime.now().millisecondsSinceEpoch-(p['time'] as int)<86400000;
 Future<void> removePost(Map p) async {final yes=await showDialog<bool>(context:nav.currentContext!,builder:(c)=>AlertDialog(title:const Text('Paylaşım silinsin mi?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Sil'))]));if(yes==true&&mounted)update(()=>posts.remove(p));}
 Widget postCard(Map p)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 Row(children:[const CircleAvatar(child:Icon(Icons.person_outline)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p['author']?.toString()??name,style:const TextStyle(fontWeight:FontWeight.bold)),Text(p['pinned']==true?'Sabitlendi':(p['audience']?.toString()??'Yerel paylaşım'),style:const TextStyle(fontSize:12))])),PopupMenuButton<String>(onSelected:(v){if(v=='edit'){compose(existing:p);}else if(v=='delete'){removePost(p);}else if(v=='pin'){update(()=>p['pinned']=p['pinned']!=true);}},itemBuilder:(c)=>[const PopupMenuItem(value:'edit',child:Text('Düzenle')),PopupMenuItem(value:'pin',child:Text(p['pinned']==true?'Sabitlemeyi kaldır':'Öne çıkar')),const PopupMenuItem(value:'delete',child:Text('Sil'))])]),
 if(p['text']!=null&&p['text']!='')Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Text(p['text'].toString(),style:const TextStyle(fontSize:16))),
 if(p['photo']!=null)GestureDetector(onTap:()=>viewPhoto(p['photo'] as String),child:photoFrame(p['photo'] as String)),
 if(p['quote']!=null)Card(child:Padding(padding:const EdgeInsets.all(12),child:Text('Alıntı • ${p['quote']}'))),
 if((p['tags']??'')!='')Text(p['tags'].toString()),if((p['mentions']??'')!='')Text(p['mentions'].toString()),const Divider(),Wrap(alignment:WrapAlignment.spaceBetween,children:[
 IconButton(tooltip:'Beğen',onPressed:()=>react(p),icon:p['reaction']!=null&&p['reaction']!=''?Text(p['reaction'].toString(),style:const TextStyle(fontSize:23)):Icon(p['liked']==true?Icons.favorite:Icons.favorite_border)),
 IconButton(tooltip:'Yorum',onPressed:()async{final v=await ask('Yorum yaz');if(v!=null&&v.isNotEmpty&&mounted)update(()=>(p['comments']??=<String>[]).add(v));},icon:const Icon(Icons.chat_bubble_outline)),
 IconButton(tooltip:'Alıntı',onPressed:()=>compose(quote:p),icon:const Icon(Icons.format_quote)),
 IconButton(tooltip:'Metni kopyala',onPressed:()async{await Clipboard.setData(ClipboardData(text:p['text']?.toString()??''));if(mounted)ScaffoldMessenger.of(nav.currentContext!).showSnackBar(const SnackBar(content:Text('Paylaşım metni kopyalandı.')));},icon:const Icon(Icons.share_outlined)),
 IconButton(tooltip:'Şikayet et',onPressed:()=>report(p),icon:const Icon(Icons.flag_outlined)),IconButton(tooltip:'Kaydet',onPressed:()=>update(()=>p['saved']=p['saved']!=true),icon:Icon(p['saved']==true?Icons.bookmark:Icons.bookmark_border))]),
 if(p['liked']==true)const Text('1 beğeni'),
 for(final comment in (p['comments'] as List? ?? []))Padding(padding:const EdgeInsets.only(top:8),child:Text('$name: $comment'))
 ])));
 String groupSearch='';
 String groupFilter='all';
 Future<void> weeklyGroupCommand(Map<String,dynamic> command) async {if(weeklyGroupBusy)return;weeklyGroupBusy=true;String message;try{final result=await WeeklyApi().submit('','',command);if(result['groupId'] is! String)throw StateError('Invalid response');message=command['type']=='createGroup'?'Halka oluşturuldu.':'Halkaya katıldınız.';}catch(_){message='İşlem doğrulanamadı. Grup listenizi kontrol edin.';}finally{weeklyGroupBusy=false;}if(!mounted)return;await showDialog<void>(context:nav.currentContext!,builder:(c)=>AlertDialog(content:Text(message),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tamam'))]));}
 bool weeklyGroupBusy=false;
 Future<void> enterWeeklyInvite() async {final code=await ask('Davet kodu');if(code==null||!mounted)return;final valid=RegExp(r'^[A-Za-z0-9_-]{32}
 const Text('Yerel önizleme: yalnızca bu cihazda oluşturulan açık halkalar gösterilir.'),
 TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Halka ara'),onChanged:(v)=>setState(()=>groupSearch=v)),
 Wrap(spacing:8,children:[for(final f in ['all','hatim','zikr']) ChoiceChip(label:Text(f=='all'?'Tümü':f=='hatim'?'Hatim':'Zikir'),selected:groupFilter==f,onSelected:(_)=>setState(()=>groupFilter=f))]),
 ...groups.where((g)=>g['private']==false&&(groupFilter=='all'||g['kind']==groupFilter)&&(g['name'] as String).toLowerCase().contains(groupSearch.toLowerCase())).map((g)=>ListTile(leading:const Icon(Icons.groups),title:Text(g['name']),subtitle:Text(g['kind']=='hatim'?'Hatim • Açık grup':'Zikir • Açık grup'),trailing:const Text('Üyesiniz'),onTap:()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>WeeklyGroupPreview(isPrivate:g['private']!=false,name:g['name'] as String,hatim:g['kind']=='hatim',target:g['target'] as int? ??1000))))),
 ]));
 Widget social(){final feed=posts.whereType<Map>().where((p)=>p['story']!=true&&(!savedOnly||p['saved']==true)).toList()..sort((a,b){final pin=(b['pinned']==true?1:0)-(a['pinned']==true?1:0);return pin!=0?pin:(b['time'] as int).compareTo(a['time'] as int);});return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 panel('Durumlar',SizedBox(height:100,child:ListView(scrollDirection:Axis.horizontal,children:[InkWell(onTap:()=>compose(story:true),child:const SizedBox(width:80,child:Column(children:[CircleAvatar(radius:28,child:Icon(Icons.add)),Text('Durum ekle')])),),for(final p in posts.whereType<Map>().where(activeStory))Padding(padding:const EdgeInsets.all(5),child:InkWell(onTap:()=>viewStory(p),child:Column(children:[avatar(p['author']?.toString()??name,radius:28),Text(p['author']?.toString()??name)])))]))),
 action('Yeni gönderi oluştur',()=>compose()),SwitchListTile(title:const Text('Kaydedilenler'),value:savedOnly,onChanged:(v)=>setState(()=>savedOnly=v)),const Text('Gönül akışı • yalnızca bu cihazda',style:TextStyle(fontSize:12)),if(feed.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('Henüz gönderi yok.')), ...feed.map(postCard)]);}
 static const privacyVersion='0.5-draft-2';
 Widget privacyPage()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 panel('KVKK ve gizlilik • prototip',const Text('Bu ekran yayın öncesi taslaktır. Veri sorumlusu kimliği, iletişim adresi, hukuki sebepler, aktarım ve saklama süreleri kesinleşmeden gerçek üyelik açılmayacaktır. Bu sürümde profil, gönderi, görsel, niyet ve sayaçlar cihazda tutulur; uygulama sunucusuna gönderilmez. Gerçek ad, telefon ve konum istenmez. Dini inanç ve sağlık bilgileri özel nitelikli olabilir; kendinizin veya başkasının hassas bilgilerini paylaşmayın.')),
 panel('Gizlilik politikası',const Text('Gerçek üyelik, reklam, analiz ve bulut aktarımı henüz etkin değildir. Galeri erişimi yalnızca seçtiğiniz görseller içindir. Cihaz verilerini aşağıdaki seçenekle temizleyebilirsiniz.')),
 panel('Kullanım ve topluluk kuralları',const Text('Taciz, spam, izinsiz kişisel bilgi paylaşımı ve yanıltıcı içerik yasaktır. Başkalarının fotoğraflarını izinsiz paylaşmayın. Şikayetler bu prototipte yalnızca cihazda tutulur.')),
 panel('Aydınlatma kaydı',Column(children:[Text(widget.prefs.getString('privacy_read')==privacyVersion?'Taslak okundu olarak işaretlendi.':'Henüz işaretlenmedi.'),action('Taslağı okudum',()async{await widget.prefs.setString('privacy_read',privacyVersion);await widget.prefs.setString('privacy_read_at',DateTime.now().toUtc().toIso8601String());if(mounted)update((){});}),const Text('Bu kayıt açık rıza veya gerçek üyelik onayı değildir.')])),
 panel('Verilerim',Column(children:[action('Cihazdaki verileri sil',clearLocal),const Text('Bu işlem yerel gönderileri, görselleri, niyetleri, grupları ve sayaçları siler. Sunucu hesabı henüz yoktur.')]))
 ]);
 Future<void> clearLocal() async {final yes=await showDialog<bool>(context:nav.currentContext!,builder:(c)=>AlertDialog(title:const Text('Tüm yerel veriler silinsin mi?'),content:const Text('Bu işlem geri alınamaz.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Sil'))]));if(yes!=true||!mounted)return;await widget.prefs.remove('avatar_photo');await widget.prefs.remove('intro_version');await widget.prefs.remove('privacy_read');await widget.prefs.remove('privacy_read_at');if(!mounted)return;update((){avatarPhoto=null;introDone=false;readNotice=false;acceptRules=false;draftNick='';tab=0;name='Misafir';groups=[];intentions=[];posts=[];reports=[];parts=List.filled(30,0);selectedParts.clear();assigned=0;done=0;count=0;savedOnly=false;dark=false;});}
 Widget avatar(String nick,{double radius=20}) {
 final chars=nick.trim().runes.take(2).toList();
 final initials=chars.isEmpty?'?':String.fromCharCodes(chars).toUpperCase();
 final photo=avatarPhoto;
 return CircleAvatar(radius:radius,backgroundColor:const Color(0xff205b48),foregroundColor:Colors.white,foregroundImage:photo!=null&&nick==name?MemoryImage(base64Decode(photo)):null,child:Text(initials));
 }
 Future<void> pickAvatar() async {
 final file=await picker.pickImage(source:ImageSource.gallery,maxWidth:512,maxHeight:512,imageQuality:80);
 if(file==null||!mounted)return;
 final bytes=await file.readAsBytes();
 if(!mounted)return;
 final encoded=base64Encode(bytes);
 await widget.prefs.setString('avatar_photo',encoded);
 if(mounted)update(()=>avatarPhoto=encoded);
 }
 Future<void> removeAvatar() async {await widget.prefs.remove('avatar_photo');if(mounted)update(()=>avatarPhoto=null);}

 Widget emailPreview()=>const EmailAccountPage();
 Widget welcome()=>Scaffold(appBar:AppBar(title:const Text('ZikirHalkası')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(24),children:[
 const Icon(Icons.nights_stay,size:64,color:Color(0xff205b48)),
 const Text('Birlikte zikir, birlikte dua.',textAlign:TextAlign.center),
 panel('Yerel deneme profili',Column(children:[
 Text(firebaseReady?'Firebase altyapısı hazır. Gerçek üyelik henüz etkin değildir.':'Firebase yapılandırması bekleniyor. Yerel deneme kullanılabilir.'),
 TextFormField(initialValue:draftNick.isEmpty?(name=='Misafir'?'':name):draftNick,maxLength:30,decoration:const InputDecoration(labelText:'Kullanıcı adı'),onChanged:(v)=>setState(()=>draftNick=v.trim())),
 OutlinedButton(onPressed:()=>openPage('KVKK ve gizlilik',privacyPage),child:const Text('Aydınlatma ve gizlilik metinleri')),
 CheckboxListTile(value:readNotice,onChanged:(v)=>setState(()=>readNotice=v??false),title:const Text('Yerel deneme aydınlatmasını okudum.')),
 CheckboxListTile(value:acceptRules,onChanged:(v)=>setState(()=>acceptRules=v??false),title:const Text('Deneme kullanım ve topluluk kurallarını kabul ediyorum.')),
 FilledButton(onPressed:readNotice&&acceptRules&&(draftNick.isNotEmpty||name!='Misafir')?finishIntro:null,child:const Text('Deneme profiliyle devam et')),
 OutlinedButton(onPressed:()=>nav.currentState!.push(MaterialPageRoute<void>(builder:(c)=>emailPreview())),child:const Text('E-posta ile üyelik — önizleme')),
 const OutlinedButton(onPressed:null,child:Text('Google ile giriş — henüz etkin değil'))
 ]))
 ])));
 Future<void> finishIntro() async {
 await widget.prefs.setString('intro_version',privacyVersion);
 await widget.prefs.setString('privacy_read',privacyVersion);
 await widget.prefs.setString('privacy_read_at',DateTime.now().toUtc().toIso8601String());
 if(mounted)update((){if(draftNick.isNotEmpty)name=draftNick;introDone=true;});
 }
 Widget profile()=>panel('Profil',Column(children:[avatar(name,radius:42),Text(name),action('Profil fotoğrafı seç',pickAvatar),TextButton(onPressed:removeAvatar,child:const Text('Fotoğrafı kaldır')),action('Kullanıcı adını değiştir',()async{final n=await ask('Kullanıcı adı');if(n!=null&&n.isNotEmpty)update(()=>name=n);}),SwitchListTile(title:const Text('Karanlık mod'),value:dark,onChanged:(v)=>update(()=>dark=v)),action('KVKK ve gizlilik',()=>openPage('KVKK ve gizlilik',privacyPage)),action('Hesap yönetimi',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const EmailAccountPage()))),action('Dualarım',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const PrivatePrayerPage()))),action('Hatırlatmalar',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const ReminderSettingsPage()))),action('Dönüşümlü halka denemesi',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const RotatingEventPreview()))),const AdminMediaEntry(),const Text('Yerel deneme sürümü • Gerçek üyelik ve reklam yok.')]));
 @override Widget build(BuildContext context)=>MaterialApp(navigatorKey:nav,debugShowCheckedModeBanner:false,title:'ZikirHalkası',theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:dark?const Color(0xff192c25):const Color(0xfff5f4ec),cardTheme:CardThemeData(color:dark?const Color(0xff263c32):Colors.white,elevation:0,margin:const EdgeInsets.symmetric(vertical:6),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:BorderSide(color:dark?const Color(0xff527e6c):const Color(0xffd8be80)))),appBarTheme:const AppBarTheme(backgroundColor:Color(0xff205b48),foregroundColor:Colors.white),colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff205b48),brightness:dark?Brightness.dark:Brightness.light)),home:Builder(builder:(context)=>!introDone?welcome():Scaffold(appBar:AppBar(title:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.nights_stay,color:Color(0xffe8d6a6)),SizedBox(width:8),Text('ZikirHalkası')]),centerTitle:true),body:ListView(padding:const EdgeInsets.all(12),children:[const Text('Birlikte zikir, birlikte dua.',textAlign:TextAlign.center),const SizedBox(height:10),[home,()=>Column(children:[discoverGroups(),social()]),createPage,friends,profile][tab]()]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'Ana sayfa'),NavigationDestination(icon:Icon(Icons.explore_outlined),label:'Keşfet'),NavigationDestination(icon:Icon(Icons.add_circle_outline),label:'Oluştur'),NavigationDestination(icon:Icon(Icons.groups_outlined),label:'Arkadaşlar'),NavigationDestination(icon:Icon(Icons.person_outline),label:'Profil')]))));
}

class EmailAccountPage extends StatefulWidget {
 const EmailAccountPage({super.key});
 @override State<EmailAccountPage> createState()=>_EmailAccountPageState();
}
class _EmailAccountPageState extends State<EmailAccountPage> {
 final email=TextEditingController(), password=TextEditingController();
 final service=AuthService();
 bool busy=false;
 String message='';
 bool get enabled=>firebaseReady && AuthService.enabled;
 @override void dispose(){email.dispose();password.dispose();super.dispose();}
 Future<void> perform(String action) async {
   if(!enabled||busy)return;
   if(['register','login','reset'].contains(action) && !email.text.trim().contains('@')){
     setState(()=>message='Geçerli bir e-posta adresi girin.');return;
   }
   if(action=='register' && password.text.length<8){
     setState(()=>message='En az 8 karakterli bir şifre seçin.');return;
   }
   setState((){busy=true;message='';});
   try {
     String result='';
     if(action=='register'){await service.register(email.text,password.text);result='Doğrulama e-postası gönderildi.';}
     else if(action=='login'){final user=await service.signIn(email.text,password.text);result=user.user?.emailVerified==true?'Giriş başarılı.':'E-posta adresinizi doğrulayın.';}
     else if(action=='reset'){await service.resetPassword(email.text);result='Uygun hesap varsa sıfırlama e-postası gönderilir.';}
     else if(action=='verify'){result=await service.refreshVerification()?'E-posta doğrulandı.':'Henüz doğrulanmadı.';}
     else if(action=='resend'){await service.resendVerification();result='Doğrulama e-postası yeniden gönderildi.';}
     else if(action=='logout'){await service.signOut();password.clear();result='Oturum kapatıldı.';}
     else {final user=await service.signInWithGoogle();result=user==null?'Giriş iptal edildi.':'Google oturumu açıldı.';}
     if(mounted)setState(()=>message=result);
   } catch (_) {if(mounted)setState(()=>message='İşlem tamamlanamadı. Bilgilerinizi kontrol edip tekrar deneyin.');}
   finally {if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(
 appBar:AppBar(title:const Text('Üyelik')),
 body:SafeArea(child:ListView(padding:const EdgeInsets.all(24),children:[
 const Icon(Icons.nights_stay,size:64,color:Color(0xff205b48)),
 const SizedBox(height:16),
 if(!enabled)const Text('Üyelik önizlemesi — gerçek hesap işlemleri kapalı.'),
 TextField(controller:email,enabled:enabled&&!busy,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'E-posta adresi')),
 TextField(controller:password,enabled:enabled&&!busy,obscureText:true,decoration:const InputDecoration(labelText:'Şifre')),
 const SizedBox(height:16),
 FilledButton(onPressed:enabled&&!busy?()=>perform('login'):null,child:const Text('Giriş yap')),
 OutlinedButton(onPressed:enabled&&!busy?()=>perform('register'):null,child:const Text('Hesap oluştur')),
 TextButton(onPressed:enabled&&!busy?()=>perform('reset'):null,child:const Text('Şifremi unuttum')),
 OutlinedButton(onPressed:enabled&&!busy?()=>perform('google'):null,child:const Text('Google ile giriş')),
 if(enabled) StreamBuilder(stream:service.changes,builder:(context,snapshot){
 final user=service.currentUser;
 if(user==null)return const SizedBox.shrink();
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Divider(),
 Text(user.emailVerified?'Oturum açık • doğrulanmış hesap':'E-posta doğrulaması bekleniyor'),
 if(!user.emailVerified)...[
 OutlinedButton(onPressed:busy?null:()=>perform('verify'),child:const Text('Doğrulamayı kontrol et')),
 TextButton(onPressed:busy?null:()=>perform('resend'),child:const Text('Doğrulama e-postasını yeniden gönder')),
 ],
 OutlinedButton(onPressed:busy?null:()=>perform('logout'),child:const Text('Oturumu kapat')),
 ]);
 }),
 if(busy)const LinearProgressIndicator(),
 if(message.isNotEmpty)Text(message),
 ])));
}

class AdminMediaEntry extends StatelessWidget {
 const AdminMediaEntry({super.key});
 @override Widget build(BuildContext context) {
  if (!firebaseReady || !AuthService.enabled) return const SizedBox.shrink();
  return StreamBuilder<User?>(
   stream: FirebaseAuth.instance.idTokenChanges(),
   builder: (context, snapshot) {
    final user = snapshot.data;
    if (user == null || !user.emailVerified) return const SizedBox.shrink();
    return FutureBuilder<IdTokenResult>(
     key: ValueKey(user.uid),
     future: user.getIdTokenResult(),
     builder: (context, token) {
      if (token.connectionState != ConnectionState.done ||
          token.data?.claims?['admin'] != true ||
          token.data?.claims?['email_verified'] != true) {
       return const SizedBox.shrink();
      }
      return ListTile(
       leading: const Icon(Icons.admin_panel_settings_outlined),
       title: const Text('Medya yönetimi'),
       onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const MediaAdminPage())),
      );
     },
    );
   },
  );
 }
}
).hasMatch(code.trim());if(valid&&WeeklyApi.enabled){await weeklyGroupCommand({'type':'joinInvite','code':code.trim()});return;}await showDialog<void>(context:nav.currentContext!,builder:(c)=>AlertDialog(title:const Text('Gizli halkaya katıl'),content:Text(valid?'Davet kodu biçimi geçerli. Sunucu bağlantısı henüz etkin değil; üyelik oluşturulmadı.':'Davet kodu geçersiz biçimde.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tamam'))]));}
 Widget discoverGroups()=>panel('Halkaları keşfet',Column(children:[
 if(WeeklyApi.enabled)action('Sunucudaki halkalar',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const WeeklyDirectoryPage()))),
 action('Davet koduyla katıl',enterWeeklyInvite),
 const Text('Yerel önizleme: yalnızca bu cihazda oluşturulan açık halkalar gösterilir.'),
 TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Halka ara'),onChanged:(v)=>setState(()=>groupSearch=v)),
 Wrap(spacing:8,children:[for(final f in ['all','hatim','zikr']) ChoiceChip(label:Text(f=='all'?'Tümü':f=='hatim'?'Hatim':'Zikir'),selected:groupFilter==f,onSelected:(_)=>setState(()=>groupFilter=f))]),
 ...groups.where((g)=>g['private']==false&&(groupFilter=='all'||g['kind']==groupFilter)&&(g['name'] as String).toLowerCase().contains(groupSearch.toLowerCase())).map((g)=>ListTile(leading:const Icon(Icons.groups),title:Text(g['name']),subtitle:Text(g['kind']=='hatim'?'Hatim • Açık grup':'Zikir • Açık grup'),trailing:const Text('Üyesiniz'),onTap:()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>WeeklyGroupPreview(isPrivate:g['private']!=false,name:g['name'] as String,hatim:g['kind']=='hatim',target:g['target'] as int? ??1000))))),
 ]));
 Widget social(){final feed=posts.whereType<Map>().where((p)=>p['story']!=true&&(!savedOnly||p['saved']==true)).toList()..sort((a,b){final pin=(b['pinned']==true?1:0)-(a['pinned']==true?1:0);return pin!=0?pin:(b['time'] as int).compareTo(a['time'] as int);});return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 panel('Durumlar',SizedBox(height:100,child:ListView(scrollDirection:Axis.horizontal,children:[InkWell(onTap:()=>compose(story:true),child:const SizedBox(width:80,child:Column(children:[CircleAvatar(radius:28,child:Icon(Icons.add)),Text('Durum ekle')])),),for(final p in posts.whereType<Map>().where(activeStory))Padding(padding:const EdgeInsets.all(5),child:InkWell(onTap:()=>viewStory(p),child:Column(children:[avatar(p['author']?.toString()??name,radius:28),Text(p['author']?.toString()??name)])))]))),
 action('Yeni gönderi oluştur',()=>compose()),SwitchListTile(title:const Text('Kaydedilenler'),value:savedOnly,onChanged:(v)=>setState(()=>savedOnly=v)),const Text('Gönül akışı • yalnızca bu cihazda',style:TextStyle(fontSize:12)),if(feed.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('Henüz gönderi yok.')), ...feed.map(postCard)]);}
 static const privacyVersion='0.5-draft-2';
 Widget privacyPage()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 panel('KVKK ve gizlilik • prototip',const Text('Bu ekran yayın öncesi taslaktır. Veri sorumlusu kimliği, iletişim adresi, hukuki sebepler, aktarım ve saklama süreleri kesinleşmeden gerçek üyelik açılmayacaktır. Bu sürümde profil, gönderi, görsel, niyet ve sayaçlar cihazda tutulur; uygulama sunucusuna gönderilmez. Gerçek ad, telefon ve konum istenmez. Dini inanç ve sağlık bilgileri özel nitelikli olabilir; kendinizin veya başkasının hassas bilgilerini paylaşmayın.')),
 panel('Gizlilik politikası',const Text('Gerçek üyelik, reklam, analiz ve bulut aktarımı henüz etkin değildir. Galeri erişimi yalnızca seçtiğiniz görseller içindir. Cihaz verilerini aşağıdaki seçenekle temizleyebilirsiniz.')),
 panel('Kullanım ve topluluk kuralları',const Text('Taciz, spam, izinsiz kişisel bilgi paylaşımı ve yanıltıcı içerik yasaktır. Başkalarının fotoğraflarını izinsiz paylaşmayın. Şikayetler bu prototipte yalnızca cihazda tutulur.')),
 panel('Aydınlatma kaydı',Column(children:[Text(widget.prefs.getString('privacy_read')==privacyVersion?'Taslak okundu olarak işaretlendi.':'Henüz işaretlenmedi.'),action('Taslağı okudum',()async{await widget.prefs.setString('privacy_read',privacyVersion);await widget.prefs.setString('privacy_read_at',DateTime.now().toUtc().toIso8601String());if(mounted)update((){});}),const Text('Bu kayıt açık rıza veya gerçek üyelik onayı değildir.')])),
 panel('Verilerim',Column(children:[action('Cihazdaki verileri sil',clearLocal),const Text('Bu işlem yerel gönderileri, görselleri, niyetleri, grupları ve sayaçları siler. Sunucu hesabı henüz yoktur.')]))
 ]);
 Future<void> clearLocal() async {final yes=await showDialog<bool>(context:nav.currentContext!,builder:(c)=>AlertDialog(title:const Text('Tüm yerel veriler silinsin mi?'),content:const Text('Bu işlem geri alınamaz.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Vazgeç')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Sil'))]));if(yes!=true||!mounted)return;await widget.prefs.remove('avatar_photo');await widget.prefs.remove('intro_version');await widget.prefs.remove('privacy_read');await widget.prefs.remove('privacy_read_at');if(!mounted)return;update((){avatarPhoto=null;introDone=false;readNotice=false;acceptRules=false;draftNick='';tab=0;name='Misafir';groups=[];intentions=[];posts=[];reports=[];parts=List.filled(30,0);selectedParts.clear();assigned=0;done=0;count=0;savedOnly=false;dark=false;});}
 Widget avatar(String nick,{double radius=20}) {
 final chars=nick.trim().runes.take(2).toList();
 final initials=chars.isEmpty?'?':String.fromCharCodes(chars).toUpperCase();
 final photo=avatarPhoto;
 return CircleAvatar(radius:radius,backgroundColor:const Color(0xff205b48),foregroundColor:Colors.white,foregroundImage:photo!=null&&nick==name?MemoryImage(base64Decode(photo)):null,child:Text(initials));
 }
 Future<void> pickAvatar() async {
 final file=await picker.pickImage(source:ImageSource.gallery,maxWidth:512,maxHeight:512,imageQuality:80);
 if(file==null||!mounted)return;
 final bytes=await file.readAsBytes();
 if(!mounted)return;
 final encoded=base64Encode(bytes);
 await widget.prefs.setString('avatar_photo',encoded);
 if(mounted)update(()=>avatarPhoto=encoded);
 }
 Future<void> removeAvatar() async {await widget.prefs.remove('avatar_photo');if(mounted)update(()=>avatarPhoto=null);}

 Widget emailPreview()=>const EmailAccountPage();
 Widget welcome()=>Scaffold(appBar:AppBar(title:const Text('ZikirHalkası')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(24),children:[
 const Icon(Icons.nights_stay,size:64,color:Color(0xff205b48)),
 const Text('Birlikte zikir, birlikte dua.',textAlign:TextAlign.center),
 panel('Yerel deneme profili',Column(children:[
 Text(firebaseReady?'Firebase altyapısı hazır. Gerçek üyelik henüz etkin değildir.':'Firebase yapılandırması bekleniyor. Yerel deneme kullanılabilir.'),
 TextFormField(initialValue:draftNick.isEmpty?(name=='Misafir'?'':name):draftNick,maxLength:30,decoration:const InputDecoration(labelText:'Kullanıcı adı'),onChanged:(v)=>setState(()=>draftNick=v.trim())),
 OutlinedButton(onPressed:()=>openPage('KVKK ve gizlilik',privacyPage),child:const Text('Aydınlatma ve gizlilik metinleri')),
 CheckboxListTile(value:readNotice,onChanged:(v)=>setState(()=>readNotice=v??false),title:const Text('Yerel deneme aydınlatmasını okudum.')),
 CheckboxListTile(value:acceptRules,onChanged:(v)=>setState(()=>acceptRules=v??false),title:const Text('Deneme kullanım ve topluluk kurallarını kabul ediyorum.')),
 FilledButton(onPressed:readNotice&&acceptRules&&(draftNick.isNotEmpty||name!='Misafir')?finishIntro:null,child:const Text('Deneme profiliyle devam et')),
 OutlinedButton(onPressed:()=>nav.currentState!.push(MaterialPageRoute<void>(builder:(c)=>emailPreview())),child:const Text('E-posta ile üyelik — önizleme')),
 const OutlinedButton(onPressed:null,child:Text('Google ile giriş — henüz etkin değil'))
 ]))
 ])));
 Future<void> finishIntro() async {
 await widget.prefs.setString('intro_version',privacyVersion);
 await widget.prefs.setString('privacy_read',privacyVersion);
 await widget.prefs.setString('privacy_read_at',DateTime.now().toUtc().toIso8601String());
 if(mounted)update((){if(draftNick.isNotEmpty)name=draftNick;introDone=true;});
 }
 Widget profile()=>panel('Profil',Column(children:[avatar(name,radius:42),Text(name),action('Profil fotoğrafı seç',pickAvatar),TextButton(onPressed:removeAvatar,child:const Text('Fotoğrafı kaldır')),action('Kullanıcı adını değiştir',()async{final n=await ask('Kullanıcı adı');if(n!=null&&n.isNotEmpty)update(()=>name=n);}),SwitchListTile(title:const Text('Karanlık mod'),value:dark,onChanged:(v)=>update(()=>dark=v)),action('KVKK ve gizlilik',()=>openPage('KVKK ve gizlilik',privacyPage)),action('Hesap yönetimi',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const EmailAccountPage()))),action('Dualarım',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const PrivatePrayerPage()))),action('Hatırlatmalar',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const ReminderSettingsPage()))),action('Dönüşümlü halka denemesi',()=>nav.currentState!.push(MaterialPageRoute(builder:(_)=>const RotatingEventPreview()))),const AdminMediaEntry(),const Text('Yerel deneme sürümü • Gerçek üyelik ve reklam yok.')]));
 @override Widget build(BuildContext context)=>MaterialApp(navigatorKey:nav,debugShowCheckedModeBanner:false,title:'ZikirHalkası',theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:dark?const Color(0xff192c25):const Color(0xfff5f4ec),cardTheme:CardThemeData(color:dark?const Color(0xff263c32):Colors.white,elevation:0,margin:const EdgeInsets.symmetric(vertical:6),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:BorderSide(color:dark?const Color(0xff527e6c):const Color(0xffd8be80)))),appBarTheme:const AppBarTheme(backgroundColor:Color(0xff205b48),foregroundColor:Colors.white),colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff205b48),brightness:dark?Brightness.dark:Brightness.light)),home:Builder(builder:(context)=>!introDone?welcome():Scaffold(appBar:AppBar(title:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.nights_stay,color:Color(0xffe8d6a6)),SizedBox(width:8),Text('ZikirHalkası')]),centerTitle:true),body:ListView(padding:const EdgeInsets.all(12),children:[const Text('Birlikte zikir, birlikte dua.',textAlign:TextAlign.center),const SizedBox(height:10),[home,()=>Column(children:[discoverGroups(),social()]),createPage,friends,profile][tab]()]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'Ana sayfa'),NavigationDestination(icon:Icon(Icons.explore_outlined),label:'Keşfet'),NavigationDestination(icon:Icon(Icons.add_circle_outline),label:'Oluştur'),NavigationDestination(icon:Icon(Icons.groups_outlined),label:'Arkadaşlar'),NavigationDestination(icon:Icon(Icons.person_outline),label:'Profil')]))));
}

class EmailAccountPage extends StatefulWidget {
 const EmailAccountPage({super.key});
 @override State<EmailAccountPage> createState()=>_EmailAccountPageState();
}
class _EmailAccountPageState extends State<EmailAccountPage> {
 final email=TextEditingController(), password=TextEditingController();
 final service=AuthService();
 bool busy=false;
 String message='';
 bool get enabled=>firebaseReady && AuthService.enabled;
 @override void dispose(){email.dispose();password.dispose();super.dispose();}
 Future<void> perform(String action) async {
   if(!enabled||busy)return;
   if(['register','login','reset'].contains(action) && !email.text.trim().contains('@')){
     setState(()=>message='Geçerli bir e-posta adresi girin.');return;
   }
   if(action=='register' && password.text.length<8){
     setState(()=>message='En az 8 karakterli bir şifre seçin.');return;
   }
   setState((){busy=true;message='';});
   try {
     String result='';
     if(action=='register'){await service.register(email.text,password.text);result='Doğrulama e-postası gönderildi.';}
     else if(action=='login'){final user=await service.signIn(email.text,password.text);result=user.user?.emailVerified==true?'Giriş başarılı.':'E-posta adresinizi doğrulayın.';}
     else if(action=='reset'){await service.resetPassword(email.text);result='Uygun hesap varsa sıfırlama e-postası gönderilir.';}
     else if(action=='verify'){result=await service.refreshVerification()?'E-posta doğrulandı.':'Henüz doğrulanmadı.';}
     else if(action=='resend'){await service.resendVerification();result='Doğrulama e-postası yeniden gönderildi.';}
     else if(action=='logout'){await service.signOut();password.clear();result='Oturum kapatıldı.';}
     else {final user=await service.signInWithGoogle();result=user==null?'Giriş iptal edildi.':'Google oturumu açıldı.';}
     if(mounted)setState(()=>message=result);
   } catch (_) {if(mounted)setState(()=>message='İşlem tamamlanamadı. Bilgilerinizi kontrol edip tekrar deneyin.');}
   finally {if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(
 appBar:AppBar(title:const Text('Üyelik')),
 body:SafeArea(child:ListView(padding:const EdgeInsets.all(24),children:[
 const Icon(Icons.nights_stay,size:64,color:Color(0xff205b48)),
 const SizedBox(height:16),
 if(!enabled)const Text('Üyelik önizlemesi — gerçek hesap işlemleri kapalı.'),
 TextField(controller:email,enabled:enabled&&!busy,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'E-posta adresi')),
 TextField(controller:password,enabled:enabled&&!busy,obscureText:true,decoration:const InputDecoration(labelText:'Şifre')),
 const SizedBox(height:16),
 FilledButton(onPressed:enabled&&!busy?()=>perform('login'):null,child:const Text('Giriş yap')),
 OutlinedButton(onPressed:enabled&&!busy?()=>perform('register'):null,child:const Text('Hesap oluştur')),
 TextButton(onPressed:enabled&&!busy?()=>perform('reset'):null,child:const Text('Şifremi unuttum')),
 OutlinedButton(onPressed:enabled&&!busy?()=>perform('google'):null,child:const Text('Google ile giriş')),
 if(enabled) StreamBuilder(stream:service.changes,builder:(context,snapshot){
 final user=service.currentUser;
 if(user==null)return const SizedBox.shrink();
 return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Divider(),
 Text(user.emailVerified?'Oturum açık • doğrulanmış hesap':'E-posta doğrulaması bekleniyor'),
 if(!user.emailVerified)...[
 OutlinedButton(onPressed:busy?null:()=>perform('verify'),child:const Text('Doğrulamayı kontrol et')),
 TextButton(onPressed:busy?null:()=>perform('resend'),child:const Text('Doğrulama e-postasını yeniden gönder')),
 ],
 OutlinedButton(onPressed:busy?null:()=>perform('logout'),child:const Text('Oturumu kapat')),
 ]);
 }),
 if(busy)const LinearProgressIndicator(),
 if(message.isNotEmpty)Text(message),
 ])));
}

class AdminMediaEntry extends StatelessWidget {
 const AdminMediaEntry({super.key});
 @override Widget build(BuildContext context) {
  if (!firebaseReady || !AuthService.enabled) return const SizedBox.shrink();
  return StreamBuilder<User?>(
   stream: FirebaseAuth.instance.idTokenChanges(),
   builder: (context, snapshot) {
    final user = snapshot.data;
    if (user == null || !user.emailVerified) return const SizedBox.shrink();
    return FutureBuilder<IdTokenResult>(
     key: ValueKey(user.uid),
     future: user.getIdTokenResult(),
     builder: (context, token) {
      if (token.connectionState != ConnectionState.done ||
          token.data?.claims?['admin'] != true ||
          token.data?.claims?['email_verified'] != true) {
       return const SizedBox.shrink();
      }
      return ListTile(
       leading: const Icon(Icons.admin_panel_settings_outlined),
       title: const Text('Medya yönetimi'),
       onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const MediaAdminPage())),
      );
     },
    );
   },
  );
 }
}
