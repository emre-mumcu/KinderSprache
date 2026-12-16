import 'dart:math' as math;

const _fillers = {
  'der', 'die', 'das', 'den', 'dem', 'des', 'ein', 'eine', 'einen', 'einem', 'bitte', // Almanca
  'the', 'a', 'an', 'please', // İngilizce
};

/// Küçük harf, noktalama yok, artikel ve dolgu sözcükleri atılmış hali.
String normalizeSpeech(String s) {
  final cleaned = s
      .toLowerCase()
      .replaceAll('ß', 'ss')
      .replaceAll(RegExp(r"[^\p{L}\p{N}\s]", unicode: true), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && !_fillers.contains(w));
  return cleaned.join(' ');
}

int _levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      cur[j] = math.min(math.min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// 0.0–1.0 arası benzerlik (1 = aynı).
double similarity(String target, String heard) {
  final a = normalizeSpeech(target);
  final b = normalizeSpeech(heard);
  if (a.isEmpty || b.isEmpty) return 0;
  return 1 - _levenshtein(a, b) / math.max(a.length, b.length);
}

/// Tanıyıcının verdiği alternatifler içinde en iyi benzerlik.
double bestSimilarity(String target, List<String> heard) =>
    heard.fold(0.0, (best, h) => math.max(best, similarity(target, h)));
