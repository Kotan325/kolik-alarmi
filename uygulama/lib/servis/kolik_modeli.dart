// MODELİ TELEFONDA ÇALIŞTIRAN DOSYA
//
// Kısaca: Formdaki 10 belirtiyi alır, modele verir, ameliyatlık olasılığını geri alır.
//
//  1. Neden telefonda?   Ahırda internet olmayabilir. Bilgiler de telefonda kalır.
//  2. Boş bırakılırsa?   Modele NaN (boş değer) gider, model kendisi doldurur.
//  3. Sonuç nasıl çıkar? 0.48'in altı Düşük, 0.48-0.74 arası Orta, 0.74 ve üstü Yüksek.
//  4. Ne kadar sürer?    Yaklaşık 6 milisaniye.
//  5. Sunucu ne işe yarar? İsteğe bağlı. Hesabı bilgisayar yapar; kapalıysa telefon devam eder.
//
// Modelin çalıştığı yer: aşağıda _telefondaHesapla

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../veri/ozellikler.dart';

enum RiskSeviyesi { dusuk, orta, yuksek }

/// Bir belirtinin sonuca etkisi: "bu belirti normal olsaydı risk ne kadar düşerdi?"
class Etki {
  final String anahtar;
  final double dusus; // olasılık farkı (0–1)
  const Etki(this.anahtar, this.dusus);
}

/// Bir değerlendirmenin sonucu.
class Tahmin {
  final double olasilik; // ameliyatlık olma olasılığı (0–1)
  final RiskSeviyesi seviye;
  final List<Etki> etkiler; // sonucu en çok etkileyen en fazla 3 belirti
  final int sureMs; // tahmin kaç milisaniye sürdü
  final String yer; // tahmin nerede yapıldı (ekranda gösterilir)
  const Tahmin(this.olasilik, this.seviye, this.etkiler, this.sureMs, this.yer);
}

/// Modeli çalıştıran sınıf. İki yol var:
///  1) Telefon (varsayılan): ONNX modeli cihazda, internetsiz çalışır.
///  2) Sunucu (isteğe bağlı): belirtiler bilgisayardaki sunucuya (sunucu/sunucu.py) gönderilir.
///     Sunucuya ulaşılamazsa otomatik olarak telefondaki modele dönülür.
/// Model dosyası ön işlemeyi de içerir: eksik doldurma + ölçekleme + one-hot + Random Forest.
class KolikModeli {
  KolikModeli._();
  static final KolikModeli instance = KolikModeli._();

  OrtSession? _oturum;
  late Map<String, dynamic>
  ozet; // uygulama_ozeti.json: eşikler, performans, grafik verileri

  // Sunucu ayarları (telefonda saklanır)
  bool sunucuAcik = false;
  String sunucuAdresi =
      'http://10.0.2.2:8000'; // 10.0.2.2 = emülatörden bilgisayar
  bool _sunucuKullanildi = false; // son tahmin gerçekten sunucudan mı geldi?

  double get esikOrta => (ozet['esik_orta'] as num).toDouble();
  double get esikYuksek => (ozet['esik_yuksek'] as num).toDouble();

  /// Uygulama açılırken bir kez çağrılır.
  Future<void> yukle() async {
    if (_oturum != null) return;
    ozet = jsonDecode(
      await rootBundle.loadString('assets/model/uygulama_ozeti.json'),
    );
    _oturum = await OnnxRuntime().createSessionFromAsset(
      'assets/model/kolik_model.onnx',
    );
    final tercih = await SharedPreferences.getInstance();
    sunucuAcik = tercih.getBool('sunucu_acik') ?? false;
    sunucuAdresi = tercih.getString('sunucu_adresi') ?? sunucuAdresi;
  }

  Future<void> sunucuAyariniKaydet(bool acik, String adres) async {
    sunucuAcik = acik;
    sunucuAdresi = adres.trim();
    final tercih = await SharedPreferences.getInstance();
    await tercih.setBool('sunucu_acik', acik);
    await tercih.setString('sunucu_adresi', sunucuAdresi);
  }

  /// 10 değer alır (sıra: ozellikSirasi), ameliyatlık olasılığını döndürür.
  /// Girilmeyen değer = null → modele NaN gider, model kendisi doldurur.
  Future<double> olasilik(List<double?> girdi) async {
    if (sunucuAcik) {
      try {
        final p = await _sunucudanSor(girdi);
        _sunucuKullanildi = true;
        return p;
      } catch (_) {
        _sunucuKullanildi = false; // sunucu yok → telefondaki modelle devam
      }
    }
    return _telefondaHesapla(girdi);
  }

  /// Yol 1: ONNX modelini telefonda çalıştır.
  Future<double> _telefondaHesapla(List<double?> girdi) async {
    // 1) 10 belirtiyi sayı listesi yap, boş olanlara NaN yaz
    final veri = Float32List.fromList([for (final v in girdi) v ?? double.nan]);
    // 2) Modelin istediği biçime çevir (tensör = sayı dizisi)
    final tensor = await OrtValue.fromList(veri, [1, ozellikSirasi.length]);
    // 3) Modeli çalıştır
    final cikti = await _oturum!.run({
      ozet['onnx_girdi_adi'] as String: tensor,
    });
    // 4) Ameliyatlık olasılığını al
    final p = await cikti['probabilities']!
        .asList(); // [[P(değil), P(ameliyatlık)]]
    await tensor.dispose();
    for (final t in cikti.values) {
      await t.dispose();
    }
    return ((p[0] as List)[1] as num).toDouble();
  }

  /// Yol 2: belirtileri sunucuya JSON olarak gönder, olasılığı geri al.
  Future<double> _sunucudanSor(List<double?> girdi) async {
    final istemci = HttpClient()
      ..connectionTimeout = const Duration(seconds: 2);
    try {
      final istek = await istemci.postUrl(Uri.parse('$sunucuAdresi/tahmin'));
      final govdeBaytlari = utf8.encode(jsonEncode({'degerler': girdi}));
      istek.headers.contentType = ContentType.json;
      istek.contentLength =
          govdeBaytlari.length; // sunucu kaç bayt okuyacağını bilsin
      istek.add(govdeBaytlari);
      final cevap = await istek.close().timeout(const Duration(seconds: 3));
      final govde = await cevap.transform(utf8.decoder).join();
      if (cevap.statusCode != 200) throw Exception(govde);
      return (jsonDecode(govde)['olasilik'] as num).toDouble();
    } finally {
      istemci.close();
    }
  }

  RiskSeviyesi seviye(double p) => p >= esikYuksek
      ? RiskSeviyesi.yuksek
      : (p >= esikOrta ? RiskSeviyesi.orta : RiskSeviyesi.dusuk);

  /// Tahmin + basit açıklama: her anormal belirti tek tek "normal" değerine çekilir;
  /// risk ne kadar düşüyorsa o belirti sonucu o kadar etkiliyordur.
  Future<Tahmin> degerlendir(List<double?> girdi) async {
    final kronometre = Stopwatch()..start();
    final p = await olasilik(girdi);
    kronometre.stop();
    final sunucudan = _sunucuKullanildi;
    // sunucuya ulaşılamadıysa açıklama hesaplarında onu tekrar bekleme
    final hesapla = sunucudan ? olasilik : _telefondaHesapla;

    final normal = Map<String, dynamic>.from(ozet['normal_degerler']);
    final etkiler = <Etki>[];
    for (var i = 0; i < ozellikSirasi.length; i++) {
      final n = normal[ozellikSirasi[i]];
      // değer girilmemişse ya da zaten normalse atla
      if (n == null || girdi[i] == null || girdi[i] == (n as num).toDouble()) {
        continue;
      }
      final kopya = List<double?>.from(girdi)..[i] = n.toDouble();
      final fark = p - await hesapla(kopya);
      if (fark > 0.02) etkiler.add(Etki(ozellikSirasi[i], fark));
    }
    etkiler.sort((a, b) => b.dusus.compareTo(a.dusus));

    final String yer;
    if (sunucudan) {
      yer = 'Tahmin sunucuda yapıldı';
    } else if (sunucuAcik) {
      yer = 'Sunucuya ulaşılamadı, tahmin cihazda internetsiz yapıldı';
    } else {
      yer = 'Tahmin cihazda, internetsiz yapıldı';
    }
    return Tahmin(
      p,
      seviye(p),
      etkiler.take(3).toList(),
      kronometre.elapsedMilliseconds,
      yer,
    );
  }

  /// Eğitim verisinde görülen aralık dışında mı? (sonuç daha az güvenilir)
  bool egitimAraligiDisinda(String anahtar, double deger) {
    final a = ozet['gecerli_araliklar'][anahtar];
    if (a == null) return false;
    return deger < (a[0] as num) || deger > (a[1] as num);
  }
}
