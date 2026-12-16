import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'language_pairs.dart';
import 'models.dart';

/// İçerik paketlerini `assets/content/<kaynak>_<hedef>/level_<n>.json` dosyalarından yükler.
class ContentRepository {
  ContentRepository({this.pair = LanguagePair.german});

  final LanguagePair pair;
  final Map<int, LevelContent> _cache = {};

  /// Bu dil çifti için içeriği hazır olan seviyeler.
  List<int> get availableLevels => pair.levels;

  Future<LevelContent> loadLevel(int level) async {
    final cached = _cache[level];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/content/${pair.id}/level_$level.json');
    final content = LevelContent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _cache[level] = content;
  }
}
