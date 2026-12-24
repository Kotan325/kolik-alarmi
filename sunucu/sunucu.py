"""Kolik Alarmı – basit tahmin sunucusu (REST API).

Telefondaki ONNX modelinin aynısını bilgisayarda çalıştırır.
Uygulamada "Sunucuda hesapla" açıksa telefon belirtileri buraya gönderir,
sunucu ameliyatlık olasılığını geri yollar.

Çalıştırma (proje klasöründen):   python sunucu/sunucu.py
Deneme (tarayıcıda):               http://localhost:8000
"""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

import numpy as np
import onnxruntime as ort

PORT = 8000
KLASOR = Path(__file__).resolve().parent.parent

# 1) Modeli ve bilgilerini bir kez yükle (sunucu açılırken)
bilgi = json.loads((KLASOR / "model" / "model_bilgisi.json").read_text(encoding="utf-8"))
model = ort.InferenceSession(str(KLASOR / "model" / "kolik_model.onnx"))
OZELLIKLER = bilgi["ozellik_sirasi"]  # 10 belirti, telefondaki sırayla aynı


def tahmin_et(degerler):
    """10 değerlik listeyi alır (bilinmeyen = None), ameliyatlık olasılığını döndürür."""
    # Boş bırakılan değer NaN olur; model içindeki ön işleme onu kendisi doldurur
    x = np.array([[np.nan if v is None else v for v in degerler]], dtype="float32")
    olasiliklar = model.run(None, {bilgi["onnx_girdi_adi"]: x})[1]  # [[P(değil), P(ameliyatlık)]]
    return float(olasiliklar[0][1])


def seviye_bul(p):
    if p >= bilgi["esik_yuksek"]:
        return "yuksek"
    if p >= bilgi["esik_orta"]:
        return "orta"
    return "dusuk"


class Istekler(BaseHTTPRequestHandler):
    def cevap_ver(self, kod, veri):
        govde = json.dumps(veri, ensure_ascii=False).encode("utf-8")
        self.send_response(kod)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.end_headers()
        self.wfile.write(govde)

    # GET /  → sunucu çalışıyor mu? (tarayıcıdan bakmak için)
    def do_GET(self):
        self.cevap_ver(200, {"durum": "çalışıyor", "model": bilgi["model"], "ozellikler": OZELLIKLER})

    # POST /tahmin  → {"degerler": [10 sayı ya da null]}
    def do_POST(self):
        if self.path != "/tahmin":
            return self.cevap_ver(404, {"hata": "Böyle bir adres yok. /tahmin kullanın."})
        try:
            uzunluk = int(self.headers.get("Content-Length", 0))
            degerler = json.loads(self.rfile.read(uzunluk))["degerler"]
            if len(degerler) != len(OZELLIKLER):
                return self.cevap_ver(400, {"hata": f"{len(OZELLIKLER)} değer gönderilmeli."})
            p = tahmin_et(degerler)
            self.cevap_ver(200, {"olasilik": p, "seviye": seviye_bul(p)})
        except (ValueError, KeyError, TypeError):
            self.cevap_ver(400, {"hata": "İstek okunamadı. Örnek: {\"degerler\": [38.5, 80, ...]}"})


if __name__ == "__main__":
    print(f"Sunucu açıldı: http://localhost:{PORT}   (kapatmak için Ctrl+C)")
    # 0.0.0.0 = aynı Wi-Fi'deki telefon da bağlanabilsin
    HTTPServer(("0.0.0.0", PORT), Istekler).serve_forever()
