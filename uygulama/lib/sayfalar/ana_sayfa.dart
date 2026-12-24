import 'package:material_ui/material_ui.dart';

import '../servis/atlar.dart';
import '../tema.dart';
import 'at_ekle_sayfasi.dart';

class AnaSayfa extends StatelessWidget {
  final void Function(String at) degerlendir;
  const AnaSayfa({super.key, required this.degerlendir});

  @override
  Widget build(BuildContext context) {
    final yazi = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: Renk.orman,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            title: const Text(
              'Kolik Alarmı',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
              ),
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/foto/pasa_banner.jpg', fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC1B2F28)],
                      stops: [.45, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          sliver: SliverList.list(
            children: [
              Text(
                'Atınızda karın ağrısı mı var?',
                style: yazi.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Birkaç belirtiyi girin; uygulama veterinerinizi ne kadar acil çağırmanız gerektiği konusunda '
                'ön değerlendirme yapsın. İnternet gerekmez.',
                style: yazi.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => degerlendir('Paşa'),
                icon: const Icon(Icons.monitor_heart_outlined),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Yeni Değerlendirme',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Atlarım',
                style: yazi.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Text(
                'Değerlendirmek için atınıza dokunun. Eklediğiniz bir atı silmek için üzerine basılı tutun.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 10),
              ListenableBuilder(
                listenable: AtDeposu.instance,
                builder: (context, _) => SizedBox(
                  height: 280,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      for (final at in AtDeposu.instance.atlar) ...[
                        _AtKarti(
                          at: at,
                          tikla: () => degerlendir(at.ad),
                          sil: at.hazir ? null : () => _silSor(context, at),
                        ),
                        const SizedBox(width: 12),
                      ],
                      _YeniAtKarti(tikla: () => _atEkle(context)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _BilgiKarti(
                ikon: Icons.info_outline,
                renk: Renk.orman,
                baslik: 'Kolik belirtileri',
                metin:
                    '• Yere yatıp yuvarlanma, sık sık kalkıp yatma\n'
                    '• Karnına bakma, karnını tekmeleme\n'
                    '• Terleme, huzursuzluk, iştahsızlık\n'
                    '• Dışkı yapmama, bağırsak seslerinin azalması',
              ),
              const SizedBox(height: 12),
              const _BilgiKarti(
                ikon: Icons.local_hospital_outlined,
                renk: Renk.yuksek,
                baslik: 'Önemli',
                metin:
                    'Bu uygulama teşhis koymaz. Kolik şüphesinde her zaman veterinerinize haber verin. '
                    'Şiddetli ve sürekli ağrıda beklemeden veteriner çağırın.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _atEkle(BuildContext context) async {
  final ad = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const AtEkleSayfasi()),
  );
  if (ad != null && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$ad eklendi')));
  }
}

Future<void> _silSor(BuildContext context, At at) async {
  final evet = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('${at.ad} silinsin mi?'),
      content: const Text(
        'At listeden ve telefondan silinir. Geçmişteki değerlendirmeleri kalır.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Renk.yuksek),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Sil'),
        ),
      ],
    ),
  );
  if (evet == true) await AtDeposu.instance.sil(at);
}

class _YeniAtKarti extends StatelessWidget {
  final VoidCallback tikla;
  const _YeniAtKarti({required this.tikla});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    child: Card(
      color: Renk.krem,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Renk.eyer.withValues(alpha: .45), width: 1.5),
      ),
      child: InkWell(
        onTap: tikla,
        borderRadius: BorderRadius.circular(18),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 40, color: Renk.eyer),
            SizedBox(height: 8),
            Text(
              'Yeni at ekle',
              style: TextStyle(color: Renk.eyer, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AtKarti extends StatelessWidget {
  final At at;
  final VoidCallback tikla;
  final VoidCallback? sil;
  const _AtKarti({required this.at, required this.tikla, this.sil});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tikla,
        onLongPress: sil,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 4 / 5, child: AtResmi(at)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    at.ad,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    at.aciklama.isEmpty ? ' ' : at.aciklama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Değerlendir →',
                    style: TextStyle(
                      color: Renk.eyer,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BilgiKarti extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final String baslik, metin;
  const _BilgiKarti({
    required this.ikon,
    required this.renk,
    required this.baslik,
    required this.metin,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: renk),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: TextStyle(fontWeight: FontWeight.w700, color: renk),
                ),
                const SizedBox(height: 4),
                Text(metin, style: const TextStyle(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
