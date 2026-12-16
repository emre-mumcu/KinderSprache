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
    this.gap,
    this.gapOptions = const [],
    this.syllables,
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

  /// Boşluk doldurma: cümlede boş bırakılacak kelime ve yanlış seçenekler.
  final String? gap;
  final List<String> gapOptions;

  /// Hecelere bölünmüş yazım, ör. "Ba-na-ne" (Harfler bölümü).
  final String? syllables;

  /// Hece listesi; yoksa kelimenin kendisi tek hecedir.
  List<String> get syllableList => (syllables ?? target).split('-');

  factory ContentItem.fromJson(Map<String, dynamic> j, String src, String tgt) => ContentItem(
    id: j['id'] as String,
    emoji: j['emoji'] as String,
    target: j[tgt] as String,
    source: j[src] as String,
    article: j['article'] as String?,
    prompt: j['prompt'] as String?,
    gap: j['gap'] as String?,
    gapOptions: [for (final o in (j['options'] as List? ?? const [])) o as String],
    syllables: j['syllables'] as String?,
  );
}

/// Ders öğelerine id ile erişim (sahne cevapları tüm seviyeden seçilebilir).
typedef ItemIndex = Map<String, ContentItem>;

/// Mini diyalog: bir karakter konuşur, çocuk doğru cevap kartını seçer.
class Scene {
  const Scene({
    required this.speaker,
    required this.target,
    required this.source,
    required this.answers,
    required this.correct,
    this.picture,
  });

  /// Konuşan karakter (emoji), ör. 🧑‍🏫.
  final String speaker;

  /// Durumu gösteren isteğe bağlı resim (ör. 🥤 = susamış).
  final String? picture;
  final String target;
  final String source;
  final List<ContentItem> answers;
  final ContentItem correct;

  factory Scene.fromJson(Map<String, dynamic> j, String src, String tgt, ItemIndex index) {
    ContentItem find(String id) => index[id] ?? (throw ArgumentError('Sahnede bilinmeyen öğe: $id'));
    final answers = [for (final a in j['answers'] as List) find(a as String)];
    final correct = find(j['correct'] as String);
    if (!answers.contains(correct)) throw ArgumentError('Doğru cevap seçeneklerde yok: ${correct.id}');
    return Scene(
      speaker: j['speaker'] as String,
      picture: j['picture'] as String?,
      target: j[tgt] as String,
      source: j[src] as String,
      answers: answers,
      correct: correct,
    );
  }
}

/// Hikâyenin bir cümlesi (Seviye 3+).
class StoryLine {
  const StoryLine({required this.emoji, required this.target, required this.source});

  final String emoji;
  final String target;
  final String source;

  factory StoryLine.fromJson(Map<String, dynamic> j, String src, String tgt) =>
      StoryLine(emoji: j['emoji'] as String, target: j[tgt] as String, source: j[src] as String);
}

class Lesson {
  const Lesson({
    required this.id,
    required this.items,
    required this.activities,
    this.scenes = const [],
    this.story = const [],
    this.letters = const [],
  });

  /// JSON'da "activities" yoksa kullanılan varsayılan ders akışı.
  static const defaultActivities = ['flashcard', 'listen_choose', 'memory', 'true_false', 'scene', 'speak'];

  final String id;
  final List<ContentItem> items;
  final List<String> activities;
  final List<Scene> scenes;

  /// Dersi açan kısa hikâye (isteğe bağlı).
  final List<StoryLine> story;

  /// Harfler bölümünde bu derste öğretilen harfler.
  final List<Letter> letters;

  /// Bir harfle başlayan kelimeler (ilk kelime harfin örneğidir: "M wie Maus").
  List<ContentItem> wordsFor(Letter l) => items.where((i) => i.target.startsWith(l.upper)).toList();

  factory Lesson.fromJson(
    Map<String, dynamic> j,
    String src,
    String tgt,
    ItemIndex index, [
    List<String> defaults = defaultActivities,
  ]) => Lesson(
    id: j['id'] as String,
    items: [for (final i in j['items'] as List) index[(i as Map<String, dynamic>)['id']]!],
    activities: [for (final a in (j['activities'] as List? ?? defaults)) a as String],
    scenes: [
      for (final s in (j['scenes'] as List? ?? const []))
        Scene.fromJson(s as Map<String, dynamic>, src, tgt, index),
    ],
    story: [
      for (final s in (j['story'] as List? ?? const []))
        StoryLine.fromJson(s as Map<String, dynamic>, src, tgt),
    ],
    letters: [
      for (final l in (j['letters'] as List? ?? const [])) Letter.fromJson(l as Map<String, dynamic>),
    ],
  );
}

/// Harfler bölümü: büyük/küçük harf ve örnekli söylenişi ("M wie Maus").
class Letter {
  const Letter({required this.upper, required this.lower, required this.say});

  final String upper;
  final String lower;

  /// Sesli okunan örnek; ebeveyn bunu kendi sesiyle de kaydedebilir.
  final String say;

  factory Letter.fromJson(Map<String, dynamic> j) =>
      Letter(upper: j['upper'] as String, lower: j['lower'] as String, say: j['say'] as String);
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

  factory Topic.fromJson(
    Map<String, dynamic> j,
    String src,
    String tgt,
    ItemIndex index, [
    List<String> defaults = Lesson.defaultActivities,
  ]) {
    final title = j['title'] as Map<String, dynamic>;
    return Topic(
      id: j['id'] as String,
      icon: j['icon'] as String,
      titleSource: title[src] as String,
      titleTarget: title[tgt] as String,
      lessons: [
        for (final l in j['lessons'] as List)
          Lesson.fromJson(l as Map<String, dynamic>, src, tgt, index, defaults),
      ],
    );
  }
}

class LevelContent {
  const LevelContent({
    required this.level,
    required this.sourceLang,
    required this.targetLang,
    required this.topics,
    required this.items,
  });

  final int level;
  final String sourceLang;
  final String targetLang;
  final List<Topic> topics;

  /// Öğe id → öğe (tekrar ve çeldiriciler için).
  final Map<String, ContentItem> items;

  factory LevelContent.fromJson(Map<String, dynamic> j) {
    final src = j['source'] as String;
    final tgt = j['target'] as String;
    final topicsJson = j['topics'] as List;
    // Seviye JSON'u kendi varsayılan ders akışını tanımlayabilir.
    final defaults = [for (final a in (j['activities'] as List? ?? Lesson.defaultActivities)) a as String];
    // 1. geçiş: tüm öğeleri indeksle (tekrarlı id hata verir).
    final index = <String, ContentItem>{};
    for (final t in topicsJson) {
      for (final l in (t as Map<String, dynamic>)['lessons'] as List) {
        for (final i in (l as Map<String, dynamic>)['items'] as List) {
          final item = ContentItem.fromJson(i as Map<String, dynamic>, src, tgt);
          if (index.containsKey(item.id)) throw ArgumentError('Tekrarlı öğe id: ${item.id}');
          index[item.id] = item;
        }
      }
    }
    // 2. geçiş: temalar, dersler ve sahneler.
    return LevelContent(
      level: j['level'] as int,
      sourceLang: src,
      targetLang: tgt,
      topics: [
        for (final t in topicsJson) Topic.fromJson(t as Map<String, dynamic>, src, tgt, index, defaults),
      ],
      items: index,
    );
  }
}
