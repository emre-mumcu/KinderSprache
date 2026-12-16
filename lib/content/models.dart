/// İçerik modeli: Seviye → Tema → Ders → Öğe.
/// Dil alanları dil koduyla tutulur (ör. "de", "tr") ki yeni dil çiftleri eklenebilsin.
library;

class ContentItem {
  const ContentItem({
    required this.id,
    required this.emoji,
    required this.target,
    required this.source,
    this.article,
    this.prompt,
  });

  final String id;
  final String emoji;

  /// Hedef dildeki metin (öğrenilen, ör. Almanca).
  final String target;

  /// Ana dildeki anlam (ör. Türkçe).
  final String source;

  /// der / die / das (yalnızca isimlerde).
  final String? article;

  /// Dinle-Seç sorusu (ör. "Wo ist der Stift?"). Yoksa şablondan üretilir.
  final String? prompt;

  factory ContentItem.fromJson(Map<String, dynamic> j, String src, String tgt) => ContentItem(
        id: j['id'] as String,
        emoji: j['emoji'] as String,
        target: j[tgt] as String,
        source: j[src] as String,
        article: j['article'] as String?,
        prompt: j['prompt'] as String?,
      );
}

class Lesson {
  const Lesson({required this.id, required this.items, required this.activities});

  final String id;
  final List<ContentItem> items;
  final List<String> activities;

  factory Lesson.fromJson(Map<String, dynamic> j, String src, String tgt) => Lesson(
        id: j['id'] as String,
        items: [
          for (final i in j['items'] as List) ContentItem.fromJson(i as Map<String, dynamic>, src, tgt),
        ],
        activities: [for (final a in (j['activities'] as List? ?? const ['flashcard'])) a as String],
      );
}

class Topic {
  const Topic({
    required this.id,
    required this.icon,
    required this.titleSource,
    required this.titleTarget,
    required this.lessons,
  });

  final String id;
  final String icon;
  final String titleSource;
  final String titleTarget;
  final List<Lesson> lessons;

  factory Topic.fromJson(Map<String, dynamic> j, String src, String tgt) {
    final title = j['title'] as Map<String, dynamic>;
    return Topic(
      id: j['id'] as String,
      icon: j['icon'] as String,
      titleSource: title[src] as String,
      titleTarget: title[tgt] as String,
      lessons: [for (final l in j['lessons'] as List) Lesson.fromJson(l as Map<String, dynamic>, src, tgt)],
    );
  }
}

class LevelContent {
  const LevelContent({
    required this.level,
    required this.sourceLang,
    required this.targetLang,
    required this.topics,
  });

  final int level;
  final String sourceLang;
  final String targetLang;
  final List<Topic> topics;

  factory LevelContent.fromJson(Map<String, dynamic> j) {
    final src = j['source'] as String;
    final tgt = j['target'] as String;
    return LevelContent(
      level: j['level'] as int,
      sourceLang: src,
      targetLang: tgt,
      topics: [for (final t in j['topics'] as List) Topic.fromJson(t as Map<String, dynamic>, src, tgt)],
    );
  }
}
