import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/emoji.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../activity.dart';

/// "Hafıza": kapalı kartlardan aynı resim çiftlerini bul. Açılan her kart
/// Almanca okunur. Puanlanmaz (pekiştirme oyunu).
class MemoryActivity extends StatefulWidget {
  const MemoryActivity({super.key, required this.lesson, required this.onDone});

  static const pairs = 4;

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<MemoryActivity> createState() => _MemoryActivityState();
}

class _MemoryActivityState extends State<MemoryActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _cards = () {
    final chosen = ([...widget.lesson.items]..shuffle(_rnd)).take(MemoryActivity.pairs).toList();
    return [...chosen, ...chosen]..shuffle(_rnd);
  }();
  final Set<int> _open = {};
  final Set<String> _matched = {};
  bool _busy = false;
  bool _started = false;
  late AudioService _audio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    if (!_started) {
      _started = true;
      _audio.speak('Aynı resimleri bul.', lang: 'tr');
    }
  }

  Future<void> _onTap(int i) async {
    if (_busy || _open.contains(i) || _matched.contains(_cards[i].id)) return;
    setState(() => _open.add(i));
    final item = _cards[i];
    if (_open.length < 2) {
      await _audio.effect(Sfx.flip);
      _audio.speak(item.target, lang: 'de');
      return;
    }
    _busy = true;
    final first = _cards[_open.first];
    await _audio.effect(Sfx.flip);
    await _audio.speak(item.target, lang: 'de');
    if (!mounted) return;
    if (first.id == item.id) {
      setState(() {
        _matched.add(item.id);
        _open.clear();
      });
      if (_matched.length == _cards.length ~/ 2) {
        await _audio.effect(Sfx.success);
        await _audio.speak('Super! Alle gefunden!', lang: 'de');
        if (mounted) widget.onDone(const ActivityResult(0, 0));
        return;
      }
      await _audio.effect(Sfx.correct);
      await _audio.speak(randomPraise(), lang: 'de');
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(_open.clear);
    }
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    const cols = 4;
    final rows = (_cards.length / cols).ceil();
    const gap = 18.0;
    return LayoutBuilder(
      builder: (context, c) {
        final size = math
            .min((c.maxWidth - (cols - 1) * gap) / cols, (c.maxHeight - (rows - 1) * gap) / rows)
            .clamp(64.0, 200.0);
        return Center(
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < _cards.length; i++)
                SizedBox(
                  width: size,
                  height: size,
                  child: _FlipCard(
                    item: _cards[i],
                    faceUp: _open.contains(i) || _matched.contains(_cards[i].id),
                    matched: _matched.contains(_cards[i].id),
                    onTap: () => _onTap(i),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({required this.item, required this.faceUp, required this.matched, required this.onTap});

  final ContentItem item;
  final bool faceUp;
  final bool matched;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      key: ValueKey(faceUp),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: faceUp ? AppColors.card : AppColors.secondary,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: matched ? AppColors.success : Colors.transparent, width: 6),
        boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 6), blurRadius: 10)],
      ),
      alignment: Alignment.center,
      child: FittedBox(child: Emoji(faceUp ? item.emoji : '❓', size: 200)),
    );
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => AnimatedBuilder(
          animation: anim,
          child: child,
          builder: (_, c) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY((1 - anim.value) * math.pi / 2),
            child: c,
          ),
        ),
        child: face,
      ),
    );
  }
}
