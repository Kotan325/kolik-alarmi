/// Uygulamanın sorduğu 10 belirti. Sıra, modelin beklediği sırayla AYNIDIR
/// (model_bilgisi.json → ozellik_sirasi).
library;

/// Sayı olarak girilen belirti (ateş, nabız, solunum).
class SayisalOzellik {
  final String anahtar, baslik, birim, ipucu;
  final double enAz, enCok; // bunun dışı imkânsız kabul edilir (yazım hatası)
  final bool zorunlu;
  const SayisalOzellik(
    this.anahtar,
    this.baslik,
    this.birim,
    this.ipucu,
    this.enAz,
    this.enCok, {
    this.zorunlu = false,
  });
}

/// Seçenekten seçilen belirti. Değerler veri setindeki kodlarla aynıdır.
class SecenekliOzellik {
  final String anahtar, baslik, ipucu;
  final Map<int, String> secenekler;
  final bool zorunlu;
  const SecenekliOzellik(
    this.anahtar,
    this.baslik,
    this.ipucu,
    this.secenekler, {
    this.zorunlu = false,
  });
}

const sayisalOzellikler = [
  SayisalOzellik(
    'ates',
    'Rektal ateş',
    '°C',
    'Termometrenin ucunu kayganlaştırıp makattan yaklaşık 1 dakika ölçün. Normal: 37,5–38,5 °C.',
    30,
    45,
  ),
  SayisalOzellik(
    'nabiz',
    'Nabız',
    'atım/dk',
    'Alt çenenin iç kenarındaki atardamarı iki parmakla hafifçe bastırın. 15 saniye sayıp 4 ile çarpın. '
        'Normal (yetişkin, dinlenirken): 28–44.',
    10,
    250,
    zorunlu: true,
  ),
  SayisalOzellik(
    'solunum',
    'Solunum sayısı',
    '/dk',
    'Atın böğrünün inip kalkmasını 1 dakika boyunca sayın. Normal (dinlenirken): 8–16.',
    2,
    150,
  ),
];

const secenekliOzellikler = [
  SecenekliOzellik('yas', 'Yaş', 'Atın yaşı.', {
    1: 'Yetişkin',
    2: 'Genç tay (<6 ay)',
  }),
  SecenekliOzellik(
    'bacak_sicakligi',
    'Bacak / kulak sıcaklığı',
    'Elinizin tersiyle bacakların alt kısmına ve kulaklara dokunun. Soğukluk dolaşım bozukluğunu gösterebilir.',
    {1: 'Normal', 2: 'Sıcak', 3: 'Serin', 4: 'Soğuk'},
  ),
  SecenekliOzellik(
    'dis_eti_rengi',
    'Diş eti rengi',
    'Üst dudağı kaldırıp diş etinin rengine bakın.',
    {
      1: 'Normal pembe',
      2: 'Parlak pembe',
      3: 'Soluk pembe',
      4: 'Soluk morumsu',
      5: 'Parlak kırmızı',
      6: 'Koyu morumsu',
    },
  ),
  SecenekliOzellik(
    'kapiller_dolum',
    'Kapiller dolum zamanı',
    'Diş etine başparmağınızla 2 saniye bastırıp bırakın. Beyazlaşan yerin tekrar pembeleşme süresini sayın.',
    {1: '3 saniyeden kısa', 2: '3 saniye veya uzun'},
  ),
  SecenekliOzellik(
    'agri',
    'Ağrı düzeyi',
    'Davranışı gözlemleyin: yere yatıp yuvarlanma, karnına bakma, karnını tekmeleme, sürekli kalkıp yatma…',
    {
      1: 'Ağrı yok, uyanık',
      2: 'Durgun',
      3: 'Ara ara hafif ağrı',
      4: 'Ara ara şiddetli ağrı',
      5: 'Sürekli şiddetli ağrı',
    },
    zorunlu: true,
  ),
  SecenekliOzellik(
    'bagirsak_sesi',
    'Bağırsak sesi',
    'Kulağınızı ya da stetoskobu karnın iki yanına dayayıp 1 dakika dinleyin.',
    {1: 'Fazla / çok hareketli', 2: 'Normal', 3: 'Az', 4: 'Hiç yok'},
  ),
  SecenekliOzellik(
    'karin_siskinligi',
    'Karında şişkinlik',
    'Atın karnına arkadan ve yandan bakın.',
    {1: 'Yok', 2: 'Hafif', 3: 'Orta', 4: 'Şiddetli'},
    zorunlu: true,
  ),
];

/// Modelin beklediği sıra: önce 3 sayısal, sonra 7 seçenekli.
const ozellikSirasi = [
  'ates',
  'nabiz',
  'solunum',
  'yas',
  'bacak_sicakligi',
  'dis_eti_rengi',
  'kapiller_dolum',
  'agri',
  'bagirsak_sesi',
  'karin_siskinligi',
];

const ozellikBasligi = {
  'ates': 'Ateş',
  'nabiz': 'Nabız',
  'solunum': 'Solunum',
  'yas': 'Yaş',
  'bacak_sicakligi': 'Bacak sıcaklığı',
  'dis_eti_rengi': 'Diş eti rengi',
  'kapiller_dolum': 'Kapiller dolum',
  'agri': 'Ağrı',
  'bagirsak_sesi': 'Bağırsak sesi',
  'karin_siskinligi': 'Karında şişkinlik',
};

/// Girilen bir değeri okunabilir metne çevirir (sonuç ve geçmiş ekranları için).
String degerMetni(String anahtar, double? deger) {
  if (deger == null) return 'Girilmedi';
  for (final s in sayisalOzellikler) {
    if (s.anahtar == anahtar) {
      return '${deger.toStringAsFixed(anahtar == 'ates' ? 1 : 0)} ${s.birim}';
    }
  }
  for (final s in secenekliOzellikler) {
    if (s.anahtar == anahtar) return s.secenekler[deger.round()] ?? '?';
  }
  return deger.toString();
}
