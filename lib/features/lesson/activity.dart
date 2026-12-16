import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Bir aktivitenin sonucu: ilk denemede doğru bilinen tur sayısı / toplam tur.
class ActivityResult {
  const ActivityResult(this.correct, this.total, [this.items = const {}]);
  final int correct;
  final int total;

  /// Öğe id → ilk denemede doğru mu (aralıklı tekrar için).
  final Map<String, bool> items;
}

typedef ActivityDone = void Function(ActivityResult result);

/// Doğruluk oranından 1–3 yıldız. En az 1 yıldız garanti (ceza yok ilkesi).
int starsForScore(int correct, int total) {
  if (total == 0) return 3;
  final ratio = correct / total;
  if (ratio >= 0.85) return 3;
  if (ratio >= 0.5) return 2;
  return 1;
}

final _rnd = math.Random();
const _praise = ['Super!', 'Toll!', 'Richtig!', 'Prima!', 'Klasse!', 'Sehr gut!'];

String randomPraise() => _praise[_rnd.nextInt(_praise.length)];

/// Yanlış cevapta kartı hafifçe sallar. [trigger] her artışta animasyon oynar.
class Shake extends StatelessWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: trigger == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (_, v, c) =>
          Transform.translate(offset: Offset(math.sin(v * math.pi * 6) * 14 * (1 - v), 0), child: c),
      child: child,
    );
  }
}
