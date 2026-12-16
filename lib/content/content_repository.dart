import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

/// İçerik paketlerini `assets/content/<kaynak>_<hedef>/level_<n>.json` dosyalarından yükler.
class ContentRepository {
  /// Uygulamada içeriği hazır olan seviyeler.
  static const availableLevels = [1, 2, 3, 4, 5];

  ContentRepository({this.pair = 'tr_de'});

  /// Dil çifti klasörü, ör. "tr_de".
  final String pair;
  final Map<int, LevelContent> _cache = {};

  Future<LevelContent> loadLevel(int level) async {
    final cached = _cache[level];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/content/$pair/level_$level.json');
    final content = LevelContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _cache[level] = content;
  }
}
