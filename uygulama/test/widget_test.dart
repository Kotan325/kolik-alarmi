import 'package:flutter_test/flutter_test.dart';
import 'package:kolik_alarmi/veri/ozellikler.dart';

void main() {
  test('Özellik sırası modelle aynı ve 10 özellik var', () {
    expect(ozellikSirasi.length, 10);
    expect([...sayisalOzellikler.map((s) => s.anahtar), ...secenekliOzellikler.map((s) => s.anahtar)], ozellikSirasi);
  });

  test('Zorunlu alanlar: nabız, ağrı, karın şişkinliği', () {
    final zorunlu = [
      ...sayisalOzellikler.where((s) => s.zorunlu).map((s) => s.anahtar),
      ...secenekliOzellikler.where((s) => s.zorunlu).map((s) => s.anahtar),
    ];
    expect(zorunlu, ['nabiz', 'agri', 'karin_siskinligi']);
  });

  test('Değer metni', () {
    expect(degerMetni('agri', 5), 'Sürekli şiddetli ağrı');
    expect(degerMetni('nabiz', null), 'Girilmedi');
  });
}
