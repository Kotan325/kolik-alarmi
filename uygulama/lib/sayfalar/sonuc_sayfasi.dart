import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../servis/kolik_modeli.dart';
import '../tema.dart';
import '../veri/ozellikler.dart';

class SonucSayfasi extends StatelessWidget {
  final String at;
  final List<double?> girdi;
  final Tahmin tahmin;
  const SonucSayfasi({
    super.key,
    required this.at,
    required this.girdi,
    required this.tahmin,
  });

  static const _oneri = {
    RiskSeviyesi.yuksek:
        'Veterinerinizi HEMEN arayın. Belirtiler, ameliyat gerektiren vakalara çok benziyor. '
        'Kliniğe nakil ihtimaline karşı hazırlanın; atı yemden uzak tutun.',
    RiskSeviyesi.orta:
        'Veterinerinizi arayın ve ölçtüğünüz değerleri iletin. '
        'Atı gözlemeye devam edin, 30 dakika sonra tekrar ölçüp değerlendirin.',
    RiskSeviyesi.dusuk:
        'Belirtiler şimdilik düşük risk gösteriyor. Yine de veterinerinizi bilgilendirin; '
        'kolik hızla kötüleşebilir. 30 dakika sonra tekrar ölçün.',
  };

  Future<void> _veterineriAra(BuildContext context) async {
    final acildi = await launchUrl(Uri(scheme: 'tel'));
    if (!acildi && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Telefon uygulaması açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final renk = Renk.risk(tahmin.seviye);
    final yuzde = (tahmin.olasilik * 100).round();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sonuç · $at',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: renk,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Icon(seviyeIkonu(tahmin.seviye), color: Colors.white, size: 54),
                const SizedBox(height: 8),
                Text(
                  seviyeAdi(tahmin.seviye),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ameliyatlık vakalara benzerlik: %$yuzde',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 14),
                _OlcekCubugu(olasilik: tahmin.olasilik),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ne yapmalı?',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _oneri[tahmin.seviye]!,
                    style: const TextStyle(height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: renk),
                    onPressed: () => _veterineriAra(context),
                    icon: const Icon(Icons.call),
                    label: const Text('Veterineri Ara'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Neden bu sonuç?',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Bu belirti normal olsaydı risk ne kadar düşerdi:',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  if (tahmin.etkiler.isEmpty)
                    const Text(
                      'Riski belirgin şekilde artıran tek bir belirti yok.',
                    )
                  else
                    for (final e in tahmin.etkiler)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${ozellikBasligi[e.anahtar]}: ${degerMetni(e.anahtar, girdi[ozellikSirasi.indexOf(e.anahtar)])}',
                              ),
                            ),
                            Text(
                              '−%${(e.dusus * 100).round()}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: renk,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ExpansionTile(
            title: const Text(
              'Girilen değerler',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            shape: const Border(),
            children: [
              for (var i = 0; i < ozellikSirasi.length; i++)
                ListTile(
                  dense: true,
                  title: Text(ozellikBasligi[ozellikSirasi[i]]!),
                  trailing: Text(
                    degerMetni(ozellikSirasi[i], girdi[i]),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .04),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '⚠️ Bu bir teşhis değildir. Sonuç, 1980\'lerde hastaneye getirilmiş 368 kolik vakasından öğrenen bir '
              'makine öğrenmesi modeline dayanır. Karar her zaman veterinerinizindir.\n'
              '${tahmin.yer} (${tahmin.sureMs} ms).',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yeşil–sarı–kırmızı ölçek üzerinde olasılığın konumu.
class _OlcekCubugu extends StatelessWidget {
  final double olasilik;
  const _OlcekCubugu({required this.olasilik});

  @override
  Widget build(BuildContext context) {
    final m = KolikModeli.instance;
    return LayoutBuilder(
      builder: (context, kutu) {
        final w = kutu.maxWidth;
        return SizedBox(
          height: 34,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: (m.esikOrta * 100).round(),
                        child: Container(
                          height: 10,
                          color: const Color(0xFFA5D6A7),
                        ),
                      ),
                      Expanded(
                        flex: ((m.esikYuksek - m.esikOrta) * 100).round(),
                        child: Container(
                          height: 10,
                          color: const Color(0xFFFFE082),
                        ),
                      ),
                      Expanded(
                        flex: ((1 - m.esikYuksek) * 100).round(),
                        child: Container(
                          height: 10,
                          color: const Color(0xFFEF9A9A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: (olasilik * w - 9).clamp(0, w - 18),
                top: 5,
                child: Container(
                  width: 18,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.black26),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
