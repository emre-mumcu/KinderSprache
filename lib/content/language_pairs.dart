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

  static const all = [german, english];
  static const defaultId = 'tr_de';

  static LanguagePair byId(String id) => all.firstWhere((p) => p.id == id, orElse: () => german);
}
