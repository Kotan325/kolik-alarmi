import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'sayfalar/ana_sayfa.dart';
import 'sayfalar/form_sayfasi.dart';
import 'sayfalar/gecmis_sayfasi.dart';
import 'sayfalar/model_sayfasi.dart';
import 'servis/atlar.dart';
import 'servis/kolik_modeli.dart';
import 'tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]); // form uygulaması: dikey
  runApp(const KolikAlarmiUygulamasi());
}

class KolikAlarmiUygulamasi extends StatelessWidget {
  const KolikAlarmiUygulamasi({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kolik Alarmı',
    debugShowCheckedModeBanner: false,
    theme: uygulamaTemasi(),
    home: const Kabuk(),
  );
}

/// Alt menülü ana iskelet. Model açılışta bir kez yüklenir.
class Kabuk extends StatefulWidget {
  const Kabuk({super.key});
  @override
  State<Kabuk> createState() => _KabukState();
}

class _KabukState extends State<Kabuk> {
  int _sekme = 0;
  String _secilenAt = 'Paşa';
  int _gecmisSurumu = 0; // yeni kayıt eklenince geçmiş ekranı yenilensin
  late final Future<void> _modelYukleme = Future.wait([
    KolikModeli.instance.yukle(),
    AtDeposu.instance.yukle(),
  ]);

  void _degerlendirmeyeGit(String at) => setState(() {
    _secilenAt = at;
    _sekme = 1;
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _modelYukleme,
      builder: (context, durum) {
        if (durum.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Model yüklenemedi.\nUygulamayı yeniden başlatın.\n\n(${durum.error})',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if (durum.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final sayfalar = [
          AnaSayfa(degerlendir: _degerlendirmeyeGit),
          FormSayfasi(
            key: ValueKey(_secilenAt),
            baslangicAti: _secilenAt,
            kaydedildi: () => setState(() => _gecmisSurumu++),
          ),
          GecmisSayfasi(key: ValueKey(_gecmisSurumu)),
          const ModelSayfasi(),
        ];
        // Geri tuşu: başka sekmedeyken önce Ana Sayfa'ya dön, uygulamadan hemen çıkma
        return PopScope(
          canPop: _sekme == 0,
          onPopInvokedWithResult: (cikti, _) {
            if (!cikti) setState(() => _sekme = 0);
          },
          child: Scaffold(
            body: IndexedStack(index: _sekme, children: sayfalar),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _sekme,
              onDestinationSelected: (i) => setState(() => _sekme = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Ana Sayfa',
                ),
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: 'Değerlendir',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'Geçmiş',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights),
                  label: 'Model',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
