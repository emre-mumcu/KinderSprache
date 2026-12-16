/// Uygulamadaki dil çiftleri. İçerik `assets/content/<id>/level_<n>.json` altındadır.
class LanguagePair {
  const LanguagePair({
    required this.id,
    required this.target,
    required this.flag,
    required this.name,
    required this.levels,
  });

  /// Klasör adı, ör. "tr_de".
  final String id;

  /// Öğrenilen dilin kodu ("de", "en"): TTS ve konuşma tanıma için.
  final String target;
  final String flag;

  /// Ebeveyn ekranında gösterilen ad (Türkçe).
  final String name;

  /// İçeriği hazır olan seviyeler.
  final List<int> levels;

  static const german = LanguagePair(
    id: 'tr_de',
    target: 'de',
    flag: '🇩🇪',
    name: 'Almanca',
    levels: [1, 2, 3, 4, 5],
  );
  static const english = LanguagePair(
    id: 'tr_en',
    target: 'en',
    flag: '🇬🇧',
    name: 'İngilizce',
    levels: [1],
  );

  /// Uygulamada seçilebilen dil çiftleri. İngilizce (tr_en) şimdilik kapalı:
  /// içeriği repoda duruyor ama pakete girmiyor. Açmak için [english] buraya ve
  /// pubspec.yaml'a `assets/content/tr_en/` eklenir.
  static const all = [german];

  /// Birden fazla dil seçilebiliyorsa dil seçimi ve bayrak gösterilir.
  static bool get hasChoice => all.length > 1;

  static bool isEnabled(String id) => all.any((p) => p.id == id);
  static const defaultId = 'tr_de';

  static LanguagePair byId(String id) => all.firstWhere((p) => p.id == id, orElse: () => german);
}
