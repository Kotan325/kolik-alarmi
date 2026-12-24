import 'package:material_ui/material_ui.dart';

import '../servis/kolik_modeli.dart';
import '../tema.dart';

/// Model kartı: performans, karışıklık matrisi, ROC eğrisi, özellik önemi, sınırlılıklar.
/// Tüm sayılar assets/model/uygulama_ozeti.json dosyasından okunur (elle yazılmış değer yok).
class ModelSayfasi extends StatelessWidget {
  const ModelSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    final o = KolikModeli.instance.ozet;
    final perf = o['performans'];
    final cm = o['karisiklik_matrisi'];
    final onem = Map<String, dynamic>.from(o['permutasyon_onemi']);
    final enBuyuk = onem.values
        .map((v) => (v as num).toDouble())
        .reduce((a, b) => a > b ? a : b);
    String y(num v) => v.toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Model Hakkında',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: _Metrik(
                  'ROC-AUC',
                  '${y(perf['tekrarli_cv_roc_auc'][0])} ± ${y(perf['tekrarli_cv_roc_auc'][1])}',
                  'Tekrarlı CV (368 kayıt)',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metrik(
                  'Yakalama (recall)',
                  '%${(perf['tekrarli_cv_recall'][0] * 100).round()}',
                  'Ameliyatlık vakalar',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _Metrik(
                  'Test ROC-AUC',
                  y(perf['test']['ROC-AUC']),
                  '%95 GA: ${y(perf['test_roc_auc_guven_araligi'][0])}–${y(perf['test_roc_auc_guven_araligi'][1])}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metrik(
                  'Test recall',
                  '%${(perf['test']['Recall'] * 100).round()}',
                  '75 kayıtlık test kümesi',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Kart(
            baslik: 'Karışıklık matrisi (test)',
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 84),
                    for (final t in ['Uyarı yok', 'Uyarı'])
                      Expanded(
                        child: Center(
                          child: Text(
                            t,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                _cmSatir('Değil', cm['TN'], cm['FP'], Renk.dusuk, Renk.orta),
                _cmSatir(
                  'Ameliyatlık',
                  cm['FN'],
                  cm['TP'],
                  Renk.yuksek,
                  Renk.dusuk,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ameliyatlık vakaları kaçırmamak öncelikli; bu yüzden yanlış alarm sayısı yüksek tutuldu.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Kart(
            baslik: 'ROC eğrisi (test)',
            child: AspectRatio(
              aspectRatio: 1.25,
              child: CustomPaint(
                painter: _RocCizer(
                  [for (final v in o['roc']['fpr']) (v as num).toDouble()],
                  [for (final v in o['roc']['tpr']) (v as num).toDouble()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Kart(
            baslik: 'Model en çok neye bakıyor? (permütasyon önemi)',
            child: Column(
              children: [
                for (final e in onem.entries.where((e) => (e.value as num) > 0))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(
                            e.key,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (e.value as num) / enBuyuk,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(5),
                            color: Renk.orman,
                            backgroundColor: Renk.orman.withValues(alpha: .1),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Kart(
            baslik: 'Model kartı',
            child: Text(
              'Model: ${o['model']} (${o['parametreler']['n_estimators']} ağaç, derinlik ${o['parametreler']['max_depth']}) + ön işleme, ONNX formatında; telefonda (istenirse sunucuda) çalışır.\n'
              'Girdi: at sahibinin ölçebildiği 10 belirti. Eğitim: ${o['egitim_ornek_sayisi']} kayıt.\n'
              'Risk eşikleri: düşük < ${o['esik_orta']} ≤ orta < ${o['esik_yuksek']} ≤ yüksek.\n\n'
              'Sınırlılıklar:\n'
              '• Veri küçük ve eski (1980\'ler, Kanada); performans tahmini belirsiz.\n'
              '• Hastaneye getirilmiş ağır vakalardan öğrendi; ahırda yanlış alarm daha sık olabilir.\n'
              '• Genç taylar (<6 ay) ve ağrı kesici verilmiş atlar için güvenilirliği düşük.\n'
              '• Teşhis veya ameliyat kararı için kullanılmamalıdır.\n\n'
              'Veri kaynağı: ${o['veri_kaynagi']}',
              style: const TextStyle(height: 1.5, fontSize: 13.5),
            ),
          ),
          const SizedBox(height: 12),
          const _SunucuKarti(),
        ],
      ),
    );
  }

  Widget _cmSatir(String etiket, num a, num b, Color ra, Color rb) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(
            etiket,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
        for (final (v, r) in [(a, ra), (b, rb)])
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: r.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$v',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: r,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Metrik extends StatelessWidget {
  final String baslik, deger, alt;
  const _Metrik(this.baslik, this.deger, this.alt);
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            deger,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Renk.orman,
            ),
          ),
          Text(
            alt,
            style: const TextStyle(fontSize: 11, color: Colors.black45),
          ),
        ],
      ),
    ),
  );
}

/// Hesaplama yeri: telefon (varsayılan) ya da bilgisayardaki sunucu (sunucu/sunucu.py).
class _SunucuKarti extends StatefulWidget {
  const _SunucuKarti();
  @override
  State<_SunucuKarti> createState() => _SunucuKartiState();
}

class _SunucuKartiState extends State<_SunucuKarti> {
  final _model = KolikModeli.instance;
  late final _adres = TextEditingController(text: _model.sunucuAdresi);
  String? _durum; // "Bağlantıyı dene" sonucu

  Future<void> _kaydet(bool acik) async {
    await _model.sunucuAyariniKaydet(acik, _adres.text);
    setState(() => _durum = null);
  }

  Future<void> _dene() async {
    await _model.sunucuAyariniKaydet(true, _adres.text);
    setState(() => _durum = 'Deneniyor…');
    // Örnek bir at gönderilir; cevap gelirse sunucu çalışıyor demektir
    final t = await _model.degerlendir([38, 48, 16, 1, 1, 1, 1, 4, 3, 2]);
    setState(
      () => _durum = t.yer.startsWith('Tahmin sunucuda')
          ? '✓ Sunucu çalışıyor (${t.sureMs} ms)'
          : '✗ Sunucuya ulaşılamadı. Adresi ve Wi-Fi\'yi kontrol edin.',
    );
  }

  @override
  void dispose() {
    _adres.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Kart(
    baslik: 'Hesaplama yeri',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sunucuda hesapla'),
          subtitle: Text(
            _model.sunucuAcik
                ? 'Belirtiler sunucuya gönderilir. Ulaşılamazsa telefon hesaplar.'
                : 'Kapalı: model telefonda, internetsiz çalışır.',
            style: const TextStyle(fontSize: 12),
          ),
          value: _model.sunucuAcik,
          onChanged: _kaydet,
        ),
        if (_model.sunucuAcik) ...[
          TextField(
            controller: _adres,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Sunucu adresi',
              helperText: 'Emülatör: http://10.0.2.2:8000\nTelefon: http://<bilgisayarın IP adresi>:8000',
              helperMaxLines: 2,
            ),
            onSubmitted: (_) => _kaydet(true),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton(
                onPressed: _dene,
                child: const Text('Bağlantıyı dene'),
              ),
              const SizedBox(width: 12),
              if (_durum != null)
                Expanded(
                  child: Text(_durum!, style: const TextStyle(fontSize: 12.5)),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _Kart extends StatelessWidget {
  final String baslik;
  final Widget child;
  const _Kart({required this.baslik, required this.child});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

class _RocCizer extends CustomPainter {
  final List<double> fpr, tpr;
  _RocCizer(this.fpr, this.tpr);

  @override
  void paint(Canvas c, Size s) {
    const sol = 28.0, alt = 22.0;
    final w = s.width - sol, h = s.height - alt;
    Offset p(double x, double y) => Offset(sol + x * w, h - y * h);
    final eksen = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1;
    c.drawLine(p(0, 0), p(1, 0), eksen);
    c.drawLine(p(0, 0), p(0, 1), eksen);
    c.drawLine(
      p(0, 0),
      p(1, 1),
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 1.2,
    );
    final yol = Path()..moveTo(p(fpr[0], tpr[0]).dx, p(fpr[0], tpr[0]).dy);
    for (var i = 1; i < fpr.length; i++) {
      yol.lineTo(p(fpr[i], tpr[i]).dx, p(fpr[i], tpr[i]).dy);
    }
    final alan = Path.from(yol)
      ..lineTo(p(1, 0).dx, p(1, 0).dy)
      ..lineTo(p(0, 0).dx, p(0, 0).dy)
      ..close();
    c.drawPath(alan, Paint()..color = Renk.orman.withValues(alpha: .12));
    c.drawPath(
      yol,
      Paint()
        ..color = Renk.orman
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    void yaz(String t, Offset o) => (TextPainter(
      text: TextSpan(
        text: t,
        style: const TextStyle(fontSize: 10, color: Colors.black54),
      ),
      textDirection: TextDirection.ltr,
    )..layout()).paint(c, o);
    yaz('Yanlış pozitif oranı', Offset(sol + w / 2 - 45, h + 6));
    yaz('1', Offset(sol - 12, 0));
    yaz('0', Offset(sol - 12, h - 8));
    yaz('Rastgele', p(.62, .55));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
