import 'package:material_ui/material_ui.dart';

/// Renk paleti: pastel arka plan, canlı vurgu.
/// Artikel renkleri (der/die/das) yalnızca artikel için kullanılır.
abstract final class AppColors {
  static const background = Color(0xFFFFF8EC);
  static const primary = Color(0xFFFF8A3D); // maskot turuncusu
  static const secondary = Color(0xFF4FB3BF);
  static const success = Color(0xFF5CC46A);
  static const star = Color(0xFFFFC83D);
  static const text = Color(0xFF3B3355);
  static const card = Colors.white;

  static const der = Color(0xFF3D7BFF);
  static const die = Color(0xFFFF4D5E);
  static const das = Color(0xFF2FB862);

  /// Tema adaları için sırayla kullanılan yumuşak renkler.
  static const islands = [
    Color(0xFFFFD6A5),
    Color(0xFFCAFFBF),
    Color(0xFF9BF6FF),
    Color(0xFFBDB2FF),
    Color(0xFFFFADAD),
    Color(0xFFFDFFB6),
  ];

  static Color? article(String? a) => switch (a) {
    'der' => der,
    'die' => die,
    'das' => das,
    _ => null,
  };
}

/// Çocuk dostu boyutlar (dp).
abstract final class AppSizes {
  static const minTouch = 64.0;
  static const gap = 16.0;
  static const radius = 28.0;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary, surface: AppColors.background);
  return ThemeData(
    fontFamily: 'Andika', // okumayı yeni öğrenenler için tasarlanmış yazı tipi (SIL OFL)
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.text),
      headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.text),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.text),
      bodyLarge: TextStyle(fontSize: 20, color: AppColors.text),
    ),
  );
}
