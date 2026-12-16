/// Faz 1 geçici veri. Faz 2'de JSON tabanlı ContentRepository ile değiştirilecek.
class TopicPreview {
  const TopicPreview(this.id, this.icon, this.titleTr, this.titleDe, {this.locked = false});

  final String id;
  final String icon;
  final String titleTr;
  final String titleDe;
  final bool locked;
}

const demoLevel1Topics = [
  TopicPreview('greetings', '👋', 'Merhaba!', 'Hallo!'),
  TopicPreview('needs', '🆘', 'Yardım', 'Ich brauche Hilfe'),
  TopicPreview('teacher', '🧑‍🏫', 'Öğretmen diyor ki', 'Die Lehrerin sagt'),
  TopicPreview('classroom', '✏️', 'Sınıfımız', 'Klassenzimmer', locked: true),
  TopicPreview('play', '🛝', 'Oyun', 'Spielen', locked: true),
  TopicPreview('colors', '🎨', 'Renkler', 'Farben', locked: true),
  TopicPreview('numbers', '🔢', 'Sayılar', 'Zahlen', locked: true),
  TopicPreview('family', '👨‍👩‍👧', 'Ailem', 'Familie', locked: true),
];
