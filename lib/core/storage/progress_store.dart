import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Çocuğun ilerlemesi; cihazda JSON olarak saklanır, dışarı gönderilmez.
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._prefs, this._lessonStars);

  static const _key = 'progress_v1';

  final SharedPreferences? _prefs;

  /// Ders id → en iyi yıldız sayısı (0–3).
  final Map<String, int> _lessonStars;

  static Future<ProgressStore> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      final stars = <String, int>{};
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        (j['lessons'] as Map<String, dynamic>? ?? {}).forEach((k, v) => stars[k] = v as int);
      }
      return ProgressStore._(prefs, stars);
    } catch (e) {
      debugPrint('İlerleme yüklenemedi: $e');
      return ProgressStore._(null, {});
    }
  }

  int starsFor(String lessonId) => _lessonStars[lessonId] ?? 0;

  bool isCompleted(String lessonId) => starsFor(lessonId) > 0;

  /// Toplam yıldız: her dersin en iyi sonucu (tekrar oynayarak şişirilemez).
  int get totalStars => _lessonStars.values.fold(0, (a, b) => a + b);

  Future<void> recordLesson(String lessonId, int stars) async {
    if (stars <= starsFor(lessonId)) return;
    _lessonStars[lessonId] = stars;
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode({'lessons': _lessonStars}));
  }
}
