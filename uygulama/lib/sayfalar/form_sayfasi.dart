import 'package:material_ui/material_ui.dart';

import '../servis/atlar.dart';
import '../servis/gecmis.dart';
import '../servis/kolik_modeli.dart';
import '../tema.dart';
import '../veri/ozellikler.dart';
import 'at_ekle_sayfasi.dart';
import 'sonuc_sayfasi.dart';

/// Belirti formu. Zorunlu alanlar: nabız, ağrı, karın şişkinliği
/// (model en çok bunlara dayanıyor – 3. notebook, eksik bilgi analizi).
class FormSayfasi extends StatefulWidget {
  final String baslangicAti;
  final VoidCallback kaydedildi;
  const FormSayfasi({
    super.key,
    required this.baslangicAti,
    required this.kaydedildi,
  });

  @override
  State<FormSayfasi> createState() => _FormSayfasiState();
}

class _FormSayfasiState extends State<FormSayfasi> {
  final _form = GlobalKey<FormState>();
  final _metin = {
    for (final s in sayisalOzellikler) s.anahtar: TextEditingController(),
  };
  final Map<String, int?> _secim = {
    for (final s in secenekliOzellikler) s.anahtar: null,
  };
  late String _at = widget.baslangicAti;
  bool _hesaplaniyor = false;
  bool _gonderildi = false;

  @override
  void initState() {
    super.initState();
    _secim['yas'] = 1; // varsayılan: yetişkin
  }

  @override
  void dispose() {
    for (final c in _metin.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _sayi(String anahtar) =>
      double.tryParse(_metin[anahtar]!.text.trim().replaceAll(',', '.'));

  List<double?> _girdi() => [
    for (final a in ozellikSirasi)
      _metin.containsKey(a) ? _sayi(a) : _secim[a]?.toDouble(),
  ];

  Future<void> _degerlendir() async {
    FocusScope.of(context)
        .unfocus(); // sonuçtan dönünce klavye kendiliğinden açılmasın
    setState(() => _gonderildi = true);
    // 1) Zorunlu alanlar dolu mu? Değilse uyar ve dur.
    final eksikSecim = secenekliOzellikler
        .where((s) => s.zorunlu && _secim[s.anahtar] == null)
        .toList();
    if (!_form.currentState!.validate() || eksikSecim.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lütfen kırmızı ile işaretli zorunlu alanları doldurun.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _hesaplaniyor = true);
    try {
      // 2) Formdaki değerleri modelin beklediği sırayla 10 sayılık listeye çevir
      final girdi = _girdi();
      // 3) Modeli çalıştır (telefonda ya da sunucuda), 4) geçmişe kaydet, 5) sonuç ekranını aç
      final tahmin = await KolikModeli.instance.degerlendir(girdi);
      await Gecmis.ekle(
        Kayit(DateTime.now(), _at, girdi, tahmin.olasilik, tahmin.seviye.index),
      );
      widget.kaydedildi();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SonucSayfasi(at: _at, girdi: girdi, tahmin: tahmin),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Değerlendirme yapılamadı: $e')));
    } finally {
      if (mounted) setState(() => _hesaplaniyor = false);
    }
  }

  Future<void> _yeniAt() async {
    final ad = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const AtEkleSayfasi()),
    );
    if (ad != null) setState(() => _at = ad); // yeni eklenen at seçili gelsin
  }

  void _temizle() => setState(() {
    for (final c in _metin.values) {
      c.clear();
    }
    _secim.updateAll((k, v) => k == 'yas' ? 1 : null);
    _gonderildi = false;
    _form.currentState
        ?.reset(); // kırmızı "Bu alan zorunlu" yazıları da silinsin
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Belirti Değerlendirmesi',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _temizle,
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Formu temizle',
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          children: [
            _Bolum(
              baslik: 'Hangi at?',
              // "Başka bir at": listeye kaydedilmeyen, bir kerelik değerlendirme
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final a in [
                    ...AtDeposu.instance.atlar.map((e) => e.ad),
                    'Başka bir at',
                  ])
                    ChoiceChip(
                      label: Text(a),
                      selected: _at == a,
                      onSelected: (_) => setState(() => _at = a),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 18, color: Renk.eyer),
                    label: const Text('Yeni at'),
                    onPressed: _yeniAt,
                  ),
                ],
              ),
            ),
            const _Aciklama(
              '* işaretli alanlar zorunludur. Bilmediğiniz alanları boş bırakabilirsiniz.',
            ),
            for (final s in sayisalOzellikler) _sayisalAlan(s),
            for (final s in secenekliOzellikler) _secenekAlani(s),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      // klavye açıkken buton alanları kapatmasın
      floatingActionButton: View.of(context).viewInsets.bottom > 0
          ? null
          : SizedBox(
              width: MediaQuery.sizeOf(context).width - 32,
              child: FilledButton.icon(
                onPressed: _hesaplaniyor ? null : _degerlendir,
                icon: _hesaplaniyor
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.analytics_outlined),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Değerlendir', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
    );
  }

  Widget _sayisalAlan(SayisalOzellik s) => _Bolum(
    baslik: '${s.baslik} (${s.birim})${s.zorunlu ? ' *' : ''}',
    ipucu: s.ipucu,
    uyari: _aralikUyarisi(s),
    child: TextFormField(
      controller: _metin[s.anahtar],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: s == sayisalOzellikler.last
          ? TextInputAction.done
          : TextInputAction.next,
      decoration: InputDecoration(
        suffixText: s.birim,
        hintText: s.zorunlu ? 'Değer girin' : 'Bilmiyorsanız boş bırakın',
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onChanged: (_) => setState(() {}),
      validator: (metin) {
        if (metin == null || metin.trim().isEmpty) {
          return s.zorunlu ? 'Bu alan zorunlu' : null;
        }
        final v = _sayi(s.anahtar);
        if (v == null) return 'Geçerli bir sayı girin';
        if (v < s.enAz || v > s.enCok) {
          return '${s.enAz.toInt()}–${s.enCok.toInt()} arasında olmalı. Değeri kontrol edin.';
        }
        return null;
      },
    ),
  );

  String? _aralikUyarisi(SayisalOzellik s) {
    final v = _sayi(s.anahtar);
    if (v == null || v < s.enAz || v > s.enCok) return null;
    return KolikModeli.instance.egitimAraligiDisinda(s.anahtar, v)
        ? 'Bu değer modelin eğitildiği aralığın dışında; sonuç daha az güvenilir olabilir.'
        : null;
  }

  Widget _secenekAlani(SecenekliOzellik s) {
    final eksik = _gonderildi && s.zorunlu && _secim[s.anahtar] == null;
    return _Bolum(
      baslik: '${s.baslik}${s.zorunlu ? ' *' : ''}',
      ipucu: s.ipucu,
      hata: eksik ? 'Bu alan zorunlu' : null,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final e in s.secenekler.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: _secim[s.anahtar] == e.key,
              onSelected: (_) => setState(() => _secim[s.anahtar] = e.key),
            ),
          if (!s.zorunlu && s.anahtar != 'yas')
            ChoiceChip(
              label: const Text('Bilmiyorum'),
              selected: _secim[s.anahtar] == null,
              onSelected: (_) => setState(() => _secim[s.anahtar] = null),
            ),
        ],
      ),
    );
  }
}

class _Bolum extends StatelessWidget {
  final String baslik;
  final String? ipucu, hata, uyari;
  final Widget child;
  const _Bolum({
    required this.baslik,
    required this.child,
    this.ipucu,
    this.hata,
    this.uyari,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Card(
      shape: hata == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Renk.yuksek),
            ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    baslik,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (ipucu != null)
                  IconButton(
                    icon: const Icon(
                      Icons.help_outline,
                      size: 20,
                      color: Renk.eyer,
                    ),
                    tooltip: 'Nasıl ölçülür?',
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      showDragHandle: true,
                      builder: (_) => Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nasıl ölçülür: ${baslik.replaceAll(' *', '').replaceAll(RegExp(r' \(.*\)'), '')}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              ipucu!,
                              style: const TextStyle(fontSize: 15, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            child,
            if (hata != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  hata!,
                  style: const TextStyle(color: Renk.yuksek, fontSize: 12),
                ),
              ),
            if (uyari != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: Renk.orta),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        uyari!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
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

class _Aciklama extends StatelessWidget {
  final String metin;
  const _Aciklama(this.metin);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(
      metin,
      style: const TextStyle(color: Colors.black54, fontSize: 12.5),
    ),
  );
}
