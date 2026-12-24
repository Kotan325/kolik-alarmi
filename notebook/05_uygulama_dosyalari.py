"""Kolik Alarmı – mobil uygulamanın okuyacağı dosyaları hazırlar.

Model, notebook çıktıları ve düzenlenmiş at fotoğrafları uygulamanın assets klasörüne kopyalanır;
uygulamadaki "Model" ekranı için tek bir özet JSON oluşturulur.
Çalıştırma (proje kök klasöründen):  python notebook/05_uygulama_dosyalari.py
"""
import json, shutil
from pathlib import Path
import pandas as pd

KOK = Path(__file__).resolve().parent.parent
MODEL, TABLO = KOK / "model", KOK / "ciktilar" / "tablolar"
ASSETS = KOK / "uygulama" / "assets"
(ASSETS / "model").mkdir(parents=True, exist_ok=True)
(ASSETS / "foto").mkdir(parents=True, exist_ok=True)

bilgi = json.loads((MODEL / "model_bilgisi.json").read_text(encoding="utf-8"))
deg = json.loads((MODEL / "degerlendirme.json").read_text(encoding="utf-8"))
tekrarli = pd.read_csv(TABLO / "tekrarli_ic_ice_cv.csv", header=[0, 1], index_col=0)
rf = tekrarli.loc["Random Forest"]

ozet = {
    "ozellik_sirasi": bilgi["ozellik_sirasi"],
    "onnx_girdi_adi": bilgi["onnx_girdi_adi"],
    "esik_orta": bilgi["esik_orta"],
    "esik_yuksek": bilgi["esik_yuksek"],
    "model": bilgi["model"],
    "parametreler": bilgi["parametreler"],
    "egitim_ornek_sayisi": bilgi["egitim_ornek_sayisi"],
    "gecerli_araliklar": deg["gecerli_araliklar"],
    # Klinik olarak normal kabul edilen değerler (veri seti dokümanından) – "neden bu sonuç?" açıklaması için
    "normal_degerler": {"ates": 37.8, "nabiz": 36, "solunum": 10, "bacak_sicakligi": 1, "dis_eti_rengi": 1,
                        "kapiller_dolum": 1, "agri": 1, "bagirsak_sesi": 2, "karin_siskinligi": 1},
    "performans": {
        "tekrarli_cv_roc_auc": [round(float(rf[("ROC-AUC", "mean")]), 3), round(float(rf[("ROC-AUC", "std")]), 3)],
        "tekrarli_cv_recall": [round(float(rf[("Recall (eşik 0.48)", "mean")]), 3), round(float(rf[("Recall (eşik 0.48)", "std")]), 3)],
        "test": deg["test"],
        "test_roc_auc_guven_araligi": [0.537, 0.806],
    },
    "karisiklik_matrisi": deg["karisiklik_matrisi"],
    "roc": deg["roc"],
    "permutasyon_onemi": deg["permutasyon_onemi"],
    "veri_kaynagi": "UCI Machine Learning Repository – Horse Colic (McLeish & Cecile, 1989), CC BY 4.0, doi:10.24432/C58W23",
}
(ASSETS / "model" / "uygulama_ozeti.json").write_text(json.dumps(ozet, ensure_ascii=False, indent=2), encoding="utf-8")
shutil.copy(MODEL / "kolik_model.onnx", ASSETS / "model" / "kolik_model.onnx")
for f in (KOK / "uygulama_fotograflari" / "duzenlenmis").glob("*.jpg"):
    shutil.copy(f, ASSETS / "foto" / f.name)
print("Hazır:", sorted(p.relative_to(KOK).as_posix() for p in ASSETS.rglob("*.*")))
