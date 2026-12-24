import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bir at: adı, kısa açıklaması ve (varsa) fotoğrafı.
class At {
  final String ad, aciklama;
  // hazır atlarda asset yolu, eklenen atlarda telefondaki dosya yolu
  final String? foto;
  final bool hazir; // Paşa ve Destan uygulamayla gelir, silinemez
  const At(this.ad, this.aciklama, this.foto, {this.hazir = false});

  ImageProvider? get resim {
    if (foto == null) return null;
    return hazir ? AssetImage(foto!) : FileImage(File(foto!));
  }

  Map<String, dynamic> toJson() => {
    'ad': ad,
    'aciklama': aciklama,
    'foto': foto,
  };
  factory At.fromJson(Map<String, dynamic> j) => At(
    j['ad'] as String,
    (j['aciklama'] ?? '') as String,
    j['foto'] as String?,
  );
}

/// Atlarım listesi. Kullanıcının eklediği atlar sadece telefonda saklanır.
class AtDeposu extends ChangeNotifier {
  AtDeposu._();
  static final instance = AtDeposu._();

  static const _anahtar = 'atlarim_v1';
  static const hazirAtlar = [
    At('Paşa', 'Kır at', 'assets/foto/pasa_portre.jpg', hazir: true),
    At(
      'Destan',
      'Doru at · eski atım',
      'assets/foto/destan_portre.jpg',
      hazir: true,
    ),
  ];

  List<At> _eklenen = [];
  List<At> get atlar => [...hazirAtlar, ..._eklenen];

  Future<void> yukle() async {
    final tercih = await SharedPreferences.getInstance();
    final kayitlar = tercih.getStringList(_anahtar) ?? [];
    _eklenen = [for (final k in kayitlar) At.fromJson(jsonDecode(k))];
    notifyListeners();
  }

  Future<void> _kaydet() async {
    final tercih = await SharedPreferences.getInstance();
    await tercih.setStringList(_anahtar, [
      for (final a in _eklenen) jsonEncode(a.toJson()),
    ]);
  }

  bool adVarMi(String ad) =>
      atlar.any((a) => a.ad.toLowerCase() == ad.trim().toLowerCase());

  /// Galeriden seçilen geçici fotoğraf uygulamanın kendi klasörüne kopyalanır,
  /// böylece galeri temizlense de atın fotoğrafı kaybolmaz.
  Future<void> ekle(String ad, String aciklama, String? geciciFoto) async {
    String? foto;
    if (geciciFoto != null) {
      final klasor = await getApplicationDocumentsDirectory();
      foto = '${klasor.path}/at_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(geciciFoto).copy(foto);
    }
    _eklenen.add(At(ad.trim(), aciklama.trim(), foto));
    await _kaydet();
    notifyListeners();
  }

  Future<void> sil(At at) async {
    _eklenen.removeWhere((a) => a.ad == at.ad);
    if (at.foto != null) {
      try {
        await File(at.foto!).delete();
      } catch (_) {} // dosya zaten yoksa sorun değil
    }
    await _kaydet();
    notifyListeners();
  }
}
