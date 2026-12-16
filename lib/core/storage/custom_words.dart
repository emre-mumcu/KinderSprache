import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../content/models.dart';
import '../widgets/emoji.dart';

/// Ebeveynin eklediği kişisel kelime (ör. öğretmenin adı, okul çantası).
class CustomWord {
  const CustomWord({
    required this.id,
    required this.target,
    required this.source,
    this.article,
    this.emoji,
    this.photo,
  });

  final String id;

  /// Almanca yazılışı, ör. "die Brotdose".
  final String target;

  /// Türkçe anlamı.
  final String source;
  final String? article;
  final String? emoji;

  /// Uygulama klasöründeki fotoğrafın dosya adı.
  final String? photo;

  Map<String, dynamic> toJson() => {
    'id': id,
    'de': target,
    'tr': source,
    if (article != null) 'article': article,
    if (emoji != null) 'emoji': emoji,
    if (photo != null) 'photo': photo,
  };

  static CustomWord fromJson(Map<String, dynamic> j) => CustomWord(
    id: j['id'] as String,
    target: j['de'] as String,
    source: j['tr'] as String? ?? '',
    article: j['article'] as String?,
    emoji: j['emoji'] as String?,
    photo: j['photo'] as String?,
  );
}

/// Kişisel kelimeler: tüm profiller için ortak, yalnızca cihazda saklanır.
/// Oyunlarda "Meine Wörter" teması olarak görünür.
class CustomWordStore extends ChangeNotifier {
  CustomWordStore._(this._prefs, this._photoDir, this._words);

  static const _key = 'custom_words_v1';

  /// Bir derste en çok / en az kaç kelime (Dinle-Seç için en az 4 gerekir).
  static const lessonSize = 6;
  static const minWords = 4;

  final SharedPreferences? _prefs;
  final Directory? _photoDir;
  final List<CustomWord> _words;

  List<CustomWord> get words => List.unmodifiable(_words);

  /// Fotoğraf saklanabiliyor mu (web'de hayır).
  bool get photosSupported => _photoDir != null;

  static Future<CustomWordStore> load() async {
    SharedPreferences? prefs;
    Directory? dir;
    var words = <CustomWord>[];
    try {
      prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        words = [for (final w in jsonDecode(raw) as List) CustomWord.fromJson(w as Map<String, dynamic>)];
      }
      if (!kIsWeb) {
        final base = await getApplicationSupportDirectory();
        dir = Directory('${base.path}/photos');
        await dir.create(recursive: true);
      }
    } catch (e) {
      debugPrint('Kişisel kelimeler yüklenemedi: $e');
    }
    return CustomWordStore._(prefs, dir, words);
  }

  Future<void> _save() async {
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode([for (final w in _words) w.toJson()]));
  }

  String? photoPath(CustomWord w) =>
      w.photo == null || _photoDir == null ? null : '${_photoDir.path}/${w.photo}';

  /// Seçilen fotoğrafı uygulamanın klasörüne kopyalar; dosya adını döner.
  Future<String?> importPhoto(String sourcePath, String id) async {
    final dir = _photoDir;
    if (dir == null) return null;
    final ext = sourcePath.contains('.') ? sourcePath.substring(sourcePath.lastIndexOf('.')) : '.jpg';
    // Her değişiklikte yeni ad: önbellekte eski resim kalmasın.
    final name = '${id}_${DateTime.now().millisecondsSinceEpoch}$ext';
    await File(sourcePath).copy('${dir.path}/$name');
    return name;
  }

  /// Kullanılmayan fotoğrafı siler (ör. düzenleme iptal edildiğinde).
  void discardPhoto(String? name) {
    final dir = _photoDir;
    if (name == null || dir == null) return;
    final f = File('${dir.path}/$name');
    if (f.existsSync()) f.deleteSync();
  }

  String newId() => 'w${DateTime.now().millisecondsSinceEpoch}';

  Future<void> save(CustomWord w) async {
    final i = _words.indexWhere((x) => x.id == w.id);
    if (i < 0) {
      _words.add(w);
    } else {
      if (_words[i].photo != w.photo) discardPhoto(_words[i].photo);
      _words[i] = w;
    }
    await _save();
  }

  Future<void> remove(String id) async {
    final i = _words.indexWhere((x) => x.id == id);
    if (i < 0) return;
    discardPhoto(_words[i].photo);
    _words.removeAt(i);
    await _save();
  }

  /// Oyunlarda kullanılan içerik öğesi. Fotoğraf varsa "file:" ile gösterilir.
  ContentItem itemFor(CustomWord w) {
    final photo = photoPath(w);
    return ContentItem(
      id: 'mine_${w.id}',
      emoji: photo != null ? '${Emoji.photoPrefix}$photo' : (w.emoji ?? '⭐'),
      target: w.target,
      source: w.source,
      article: w.article,
    );
  }

  /// "Meine Wörter" teması; en az [minWords] kelime yoksa null.
  Topic? topic() {
    if (_words.length < minWords) return null;
    final items = [for (final w in _words) itemFor(w)];
    // 6'şarlı dersler; son ders 4'ten azsa bir öncekine eklenir.
    final chunks = <List<ContentItem>>[];
    for (var i = 0; i < items.length; i += lessonSize) {
      chunks.add(items.sublist(i, i + lessonSize > items.length ? items.length : i + lessonSize));
    }
    if (chunks.length > 1 && chunks.last.length < minWords) {
      final last = chunks.removeLast();
      chunks.last.addAll(last);
    }
    return Topic(
      id: 'mine',
      icon: '⭐',
      titleSource: 'Benim kelimelerim',
      titleTarget: 'Meine Wörter',
      lessons: [
        for (var i = 0; i < chunks.length; i++)
          Lesson(
            id: 'mine_${i + 1}',
            items: chunks[i],
            activities: const ['flashcard', 'listen_choose', 'memory', 'article_sort', 'true_false', 'speak'],
          ),
      ],
    );
  }
}
