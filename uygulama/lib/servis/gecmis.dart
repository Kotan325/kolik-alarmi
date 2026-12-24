import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Yapılan bir değerlendirme. Sadece telefonda saklanır, hiçbir yere gönderilmez.
class Kayit {
  final DateTime zaman;
  final String at;
  final List<double?> girdi;
  final double olasilik;
  final int seviye; // RiskSeviyesi.index

  Kayit(this.zaman, this.at, this.girdi, this.olasilik, this.seviye);

  Map<String, dynamic> toJson() => {
    'zaman': zaman.toIso8601String(),
    'at': at,
    'girdi': girdi,
    'olasilik': olasilik,
    'seviye': seviye,
  };

  factory Kayit.fromJson(Map<String, dynamic> j) => Kayit(
    DateTime.parse(j['zaman']),
    j['at'],
    [for (final v in j['girdi']) (v as num?)?.toDouble()],
    (j['olasilik'] as num).toDouble(),
    j['seviye'],
  );
}

class Gecmis {
  static const _anahtar = 'gecmis';

  static Future<List<Kayit>> hepsi() async {
    final sp = await SharedPreferences.getInstance();
    final liste = sp.getStringList(_anahtar) ?? [];
    return [for (final s in liste) Kayit.fromJson(jsonDecode(s))]
      ..sort((a, b) => b.zaman.compareTo(a.zaman));
  }

  static Future<void> ekle(Kayit k) async {
    final sp = await SharedPreferences.getInstance();
    final liste = sp.getStringList(_anahtar) ?? [];
    sp.setStringList(_anahtar, [...liste, jsonEncode(k.toJson())]);
  }

  static Future<void> temizle() async =>
      (await SharedPreferences.getInstance()).remove(_anahtar);
}
