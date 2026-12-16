import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ebeveynin değiştirebildiği ayarlar.
class AppSettings {
  double speechRate = 0.45;
  bool speakEnabled = true;
  bool turkishHints = true;
  bool unlockAll = false;
  bool sfxEnabled = true;

  Map<String, dynamic> toJson() => {
    'speechRate': speechRate,
    'speakEnabled': speakEnabled,
    'turkishHints': turkishHints,
    'unlockAll': unlockAll,
    'sfxEnabled': sfxEnabled,
  };

  static AppSettings fromJson(Map<String, dynamic>? j) {
    final s = AppSettings();
    if (j == null) return s;
    s.speechRate = (j['speechRate'] as num?)?.toDouble() ?? s.speechRate;
    s.speakEnabled = j['speakEnabled'] as bool? ?? s.speakEnabled;
    s.turkishHints = j['turkishHints'] as bool? ?? s.turkishHints;
    s.unlockAll = j['unlockAll'] as bool? ?? s.unlockAll;
    s.sfxEnabled = j['sfxEnabled'] as bool? ?? s.sfxEnabled;
    return s;
  }
}

/// Aralıklı tekrar (Leitner) kaydı: kutu 1–5 ve bir sonraki tekrar günü.
class LeitnerEntry {
  LeitnerEntry(this.box, this.due);
  int box;
  DateTime due;
}

/// Çocuğun ilerlemesi ve ayarlar; cihazda JSON olarak saklanır, dışarı gönderilmez.
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._key, this._prefs, this._lessonStars, this._leitner, this.settings);

  /// Varsayılan (ilk) profilin anahtarı; eski sürümlerle uyumlu.
  static const defaultKey = 'progress_v1';

  final String _key;

  /// Kutu → gün aralığı (kutu 1: ertesi gün … kutu 5: iki hafta sonra).
  static const intervals = [0, 1, 2, 4, 7, 14];

  final SharedPreferences? _prefs;
  final Map<String, int> _lessonStars;
  final Map<String, LeitnerEntry> _leitner;
  final AppSettings settings;

  static DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static Future<ProgressStore> load({String key = defaultKey}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      final stars = <String, int>{};
      final leitner = <String, LeitnerEntry>{};
      Map<String, dynamic>? settings;
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        (j['lessons'] as Map<String, dynamic>? ?? {}).forEach((k, v) => stars[k] = v as int);
        (j['leitner'] as Map<String, dynamic>? ?? {}).forEach((k, v) {
          final l = v as List;
          leitner[k] = LeitnerEntry(l[0] as int, DateTime.parse(l[1] as String));
        });
        settings = j['settings'] as Map<String, dynamic>?;
      }
      return ProgressStore._(key, prefs, stars, leitner, AppSettings.fromJson(settings));
    } catch (e) {
      debugPrint('İlerleme yüklenemedi: $e');
      return ProgressStore._(key, null, {}, {}, AppSettings());
    }
  }

  Future<void> _save() async {
    notifyListeners();
    await _prefs?.setString(
      _key,
      jsonEncode({
        'lessons': _lessonStars,
        'leitner': {
          for (final e in _leitner.entries)
            e.key: [e.value.box, e.value.due.toIso8601String().substring(0, 10)],
        },
        'settings': settings.toJson(),
      }),
    );
  }

  // ---- Dersler ----
  int starsFor(String lessonId) => _lessonStars[lessonId] ?? 0;

  bool isCompleted(String lessonId) => starsFor(lessonId) > 0;

  /// Toplam yıldız: her dersin en iyi sonucu (tekrar oynayarak şişirilemez).
  int get totalStars => _lessonStars.values.fold(0, (a, b) => a + b);

  int get completedLessons => _lessonStars.length;

  Future<void> recordLesson(String lessonId, int stars) async {
    if (stars <= starsFor(lessonId)) return;
    _lessonStars[lessonId] = stars;
    await _save();
  }

  // ---- Aralıklı tekrar ----
  /// Doğru → üst kutu, yanlış → kutu 1. Sonraki tekrar günü kutuya göre belirlenir.
  Future<void> recordItems(Map<String, bool> results) async {
    if (results.isEmpty) return;
    final now = today();
    results.forEach((id, correct) {
      final current = _leitner[id]?.box ?? 1;
      final box = correct ? (current + 1).clamp(1, 5) : 1;
      _leitner[id] = LeitnerEntry(box, now.add(Duration(days: intervals[box])));
    });
    await _save();
  }

  /// Tekrar zamanı gelmiş öğeler (en zor olanlar önce).
  List<String> dueItems() {
    final now = today();
    final due = _leitner.entries.where((e) => !e.value.due.isAfter(now)).toList()
      ..sort((a, b) => a.value.box.compareTo(b.value.box));
    return [for (final e in due) e.key];
  }

  /// Görülmüş tüm öğeler, en zayıftan en güçlüye.
  List<String> seenItemsByWeakness() {
    final all = _leitner.entries.toList()..sort((a, b) => a.value.box.compareTo(b.value.box));
    return [for (final e in all) e.key];
  }

  int get seenCount => _leitner.length;

  /// Kutu 3 ve üstü: birkaç kez üst üste doğru bilinmiş.
  int get learnedCount => _leitner.values.where((e) => e.box >= 3).length;

  // ---- Ayarlar ----
  Future<void> updateSettings(void Function(AppSettings s) change) async {
    change(settings);
    await _save();
  }

  Future<void> reset() async {
    _lessonStars.clear();
    _leitner.clear();
    await _save();
  }
}
