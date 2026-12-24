# Kolik Alarmı

At sahipleri için kolik aciliyet değerlendirme uygulaması.
Muhammet KOTAN · BİLM321 Makine Öğrenmesi

| Klasör / dosya | İçindekiler |
|---|---|
| `notebook/01` | Veri hazırlama ve veri analizi |
| `notebook/02` | Model eğitimi, karşılaştırma, ONNX'e çevirme |
| `notebook/03` | Test sonuçları, hata analizi, açıklanabilirlik |
| `notebook/04` | Tekrarlı iç içe çapraz doğrulama |
| `notebook/05` | Model ve fotoğrafları uygulamaya kopyalayan kod |
| `veri/`, `model/`, `ciktilar/` | Veri seti, eğitilmiş model, grafik ve tablolar |
| `uygulama/` | Flutter mobil uygulama (kodlar `uygulama/lib` içinde) |
| `sunucu/sunucu.py` | İsteğe bağlı tahmin sunucusu: `python sunucu/sunucu.py` |
| `apk/` | Telefona kurulacak uygulama (yeni ve eski telefonlar için) |

## Çalıştırma

1. **Uygulama:** `apk/KolikAlarmi.apk` dosyasını Android telefona kur.
2. **Notebook'lar:** `notebook` klasöründe 01 → 02 → 03 → 04 sırasıyla çalıştır.
3. **Sunucu (isteğe bağlı):** `python sunucu/sunucu.py`

## Veri

Horse Colic, UCI Machine Learning Repository (McLeish ve Cecile, 1989), CC BY 4.0, https://doi.org/10.24432/C58W23

Uygulama teşhis koymaz; karar her zaman veterinerindir.
