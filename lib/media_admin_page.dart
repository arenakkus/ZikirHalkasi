import 'package:flutter/material.dart';
import 'media_settings_service.dart';

class MediaAdminPage extends StatefulWidget {
  const MediaAdminPage({super.key});
  @override
  State<MediaAdminPage> createState() => _MediaAdminPageState();
}

class _MediaAdminPageState extends State<MediaAdminPage> {
  final service = MediaSettingsService();
  bool ready = false, busy = true;
  bool photos = false, videos = false, downloads = false;
  int photoKB = 300, videoKB = 2048, seconds = 15, daily = 5;
  String message = '';

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    try {
      final d = await service.readForAdmin();
      if (!mounted) return;
      setState(() {
        photos = d?['photosEnabled'] == true;
        videos = d?['videosEnabled'] == true;
        downloads = d?['downloadsEnabled'] == true;
        photoKB = ((d?['photoMaxBytes'] as int? ?? 307200) ~/ 1024).clamp(1,500).toInt();
        videoKB = ((d?['videoMaxBytes'] as int? ?? 2097152) ~/ 1024).clamp(1,2048).toInt();
        seconds = (d?['videoMaxSeconds'] as int? ?? 15).clamp(1,30).toInt();
        daily = (d?['dailyLimit'] as int? ?? 5).clamp(0,20).toInt();
        ready = true; busy = false; message = '';
      });
    } catch (_) {
      if (mounted) setState(() { ready = false; busy = false; message = 'Ayarlar okunamadı veya yönetici yetkisi yok.'; });
    }
  }

  Future<void> save({bool stop = false}) async {
    if (!ready || busy) return;
    if (stop) {
      final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
        title: const Text('Medya işlemlerini durdur?'),
        content: const Text('Yükleme ve indirme izinleri kapatılacak.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context,false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context,true), child: const Text('Durdur')),
        ],
      ));
      if (confirmed != true || !mounted) return;
    }
    setState(() { busy = true; message = ''; });
    try {
      await service.save(photosEnabled: !stop && photos, videosEnabled: !stop && videos,
        downloadsEnabled: !stop && downloads, photoMaxBytes: photoKB * 1024,
        videoMaxBytes: videoKB * 1024, videoMaxSeconds: seconds, dailyLimit: stop ? 0 : daily);
      if (!mounted) return;
      setState(() {
        if (stop) { photos = false; videos = false; downloads = false; daily = 0; }
        message = 'Ayarlar kaydedildi.';
      });
    } catch (_) {
      if (mounted) setState(() => message = 'Ayarlar kaydedilemedi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget limit(String label, int value, int min, int max, ValueChanged<int> change) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label: $value'),
      Slider(value: value.toDouble(), min: min.toDouble(), max: max.toDouble(),
        divisions: max-min, onChanged: busy ? null : (v) => setState(() => change(v.round()))),
    ]);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Medya yönetimi')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      if (busy) const LinearProgressIndicator(),
      if (ready) ...[
        SwitchListTile(title: const Text('Fotoğraf yükleme'), value: photos, onChanged: busy ? null : (v) => setState(() => photos = v)),
        SwitchListTile(title: const Text('Video yükleme'), value: videos, onChanged: busy ? null : (v) => setState(() => videos = v)),
        SwitchListTile(title: const Text('Medya indirme'), value: downloads, onChanged: busy ? null : (v) => setState(() => downloads = v)),
        limit('Fotoğraf (KB)', photoKB, 1, 500, (v) => photoKB = v),
        limit('Video (KB)', videoKB, 1, 2048, (v) => videoKB = v),
        limit('Video süresi (sn)', seconds, 1, 30, (v) => seconds = v),
        limit('Günlük paylaşım', daily, 0, 20, (v) => daily = v),
        FilledButton(onPressed: busy ? null : () => save(), child: const Text('Ayarları kaydet')),
        OutlinedButton(onPressed: busy ? null : () => save(stop:true), child: const Text('Tüm medyayı durdur')),
      ],
      if (!ready && !busy) OutlinedButton(onPressed: () { setState(() => busy = true); load(); }, child: const Text('Tekrar dene')),
      if (message.isNotEmpty) Text(message),
      const Text('Medya sunucu kontrolleri tamamlanmadan gerçek yüklemeler açılmamalıdır.'),
    ]),
  );
}
