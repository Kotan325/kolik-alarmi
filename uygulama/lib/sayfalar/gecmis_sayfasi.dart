import 'package:material_ui/material_ui.dart';

import '../servis/gecmis.dart';
import '../servis/kolik_modeli.dart';
import '../tema.dart';
import '../veri/ozellikler.dart';

class GecmisSayfasi extends StatefulWidget {
  const GecmisSayfasi({super.key});
  @override
  State<GecmisSayfasi> createState() => _GecmisSayfasiState();
}

class _GecmisSayfasiState extends State<GecmisSayfasi> {
  late Future<List<Kayit>> _kayitlar = Gecmis.hepsi();

  String _zaman(DateTime z) {
    final fark = DateTime.now().difference(z);
    if (fark.inMinutes < 1) return 'az önce';
    if (fark.inMinutes < 60) return '${fark.inMinutes} dk önce';
    if (fark.inHours < 24) return '${fark.inHours} saat önce';
    String iki(int n) => n.toString().padLeft(2, '0');
    return '${iki(z.day)}.${iki(z.month)}.${z.year} ${iki(z.hour)}:${iki(z.minute)}';
  }

  Future<void> _temizle() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Geçmiş silinsin mi?'),
        content: const Text(
          'Telefondaki tüm değerlendirme kayıtları silinecek. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (onay == true) {
      await Gecmis.temizle();
      setState(() => _kayitlar = Gecmis.hepsi());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Geçmiş',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _temizle,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Geçmişi sil',
          ),
        ],
      ),
      body: FutureBuilder(
        future: _kayitlar,
        builder: (context, durum) {
          final liste = durum.data ?? [];
          if (durum.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (liste.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Henüz değerlendirme yok.\nYaptığınız değerlendirmeler burada, sadece bu telefonda saklanır.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: liste.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final k = liste[i];
              final s = RiskSeviyesi.values[k.seviye];
              return Card(
                child: ExpansionTile(
                  shape: const Border(),
                  leading: CircleAvatar(
                    backgroundColor: Renk.risk(s),
                    child: Icon(seviyeIkonu(s), color: Colors.white),
                  ),
                  title: Text(
                    '${k.at} · ${seviyeAdi(s)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${_zaman(k.zaman)} · benzerlik %${(k.olasilik * 100).round()}',
                  ),
                  children: [
                    for (var j = 0; j < ozellikSirasi.length; j++)
                      ListTile(
                        dense: true,
                        title: Text(ozellikBasligi[ozellikSirasi[j]]!),
                        trailing: Text(
                          degerMetni(ozellikSirasi[j], k.girdi[j]),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
