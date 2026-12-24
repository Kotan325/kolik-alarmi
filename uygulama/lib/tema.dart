import 'package:material_ui/material_ui.dart';

import 'servis/kolik_modeli.dart';

/// Renkler: doğa/ahır tonları (orman yeşili + eyer kahvesi), risk için trafik ışığı renkleri.
class Renk {
  static const orman = Color(0xFF2F5D50);
  static const eyer = Color(0xFF9C5B2E);
  static const krem = Color(0xFFF7F3EC);
  static const dusuk = Color(0xFF2E7D32);
  static const orta = Color(0xFFE0A100);
  static const yuksek = Color(0xFFC62828);

  static Color risk(RiskSeviyesi s) => switch (s) {
    RiskSeviyesi.dusuk => dusuk,
    RiskSeviyesi.orta => orta,
    RiskSeviyesi.yuksek => yuksek,
  };
}

String seviyeAdi(RiskSeviyesi s) => switch (s) {
  RiskSeviyesi.dusuk => 'DÜŞÜK RİSK',
  RiskSeviyesi.orta => 'ORTA RİSK',
  RiskSeviyesi.yuksek => 'YÜKSEK RİSK',
};

IconData seviyeIkonu(RiskSeviyesi s) => switch (s) {
  RiskSeviyesi.dusuk => Icons.check_circle_rounded,
  RiskSeviyesi.orta => Icons.warning_amber_rounded,
  RiskSeviyesi.yuksek => Icons.emergency_rounded,
};

ThemeData uygulamaTemasi() {
  final renkler = ColorScheme.fromSeed(
    seedColor: Renk.orman,
    secondary: Renk.eyer,
    surface: Renk.krem,
  );
  return ThemeData(
    colorScheme: renkler,
    scaffoldBackgroundColor: Renk.krem,
    appBarTheme: const AppBarTheme(
      backgroundColor: Renk.krem,
      centerTitle: false,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.black.withValues(alpha: .06)),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
