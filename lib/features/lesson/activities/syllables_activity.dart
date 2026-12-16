import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/picture_card.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Hece say" (Silben klatschen): kelime dinlenir, hece sayısı kadar 👏 seçilir.
/// Çözülünce kelime okuldaki gibi mavi/kırmızı hecelerle gösterilir.
class SyllablesActivity extends StatefulWidget {
  const SyllablesActivity({super.key, required this.lesson, required this.onDone});

  static const rounds = 5;

  final Lesson lesson;
  final ActivityDone onDone;

  static bool canPlay(Lesson l) => l.items.where((i) => i.syllables != null).length >= 3;

  @override
  State<SyllablesActivity> createState() => _SyllablesActivityState();
}

class _SyllablesActivityState extends State<SyllablesActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _queue =
      (widget.lesson.items.where((i) => i.syllables != null).toList()..shuffle(_rnd))
          .take(SyllablesActivity.rounds)
          .toList();
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  final Set<int> _wrong = {};
  final Map<int, int> _shakes = {};
  bool _missed = false;
  bool _solved = false;
  final Map<String, bool> _results = {};

  ContentItem get _item => _queue[_round];
  int get _count => _item.syllableList.length;

  /// Seçenekler: 1–3 alkış (4 heceli kelimede 2–4).
  List<int> get _options => _count > 3 ? [2, 3, 4] : [1, 2, 3];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    if (!_started) {
      _started = true;
      _intro();
    }
  }

  Future<void> _intro() async {
    await _audio.speak('Kelimeyi dinle ve alkışla. Kaç kere alkışladın?', lang: 'tr');
    if (mounted) await _speakWord();
  }

  Future<void> _speakWord() => _audio.speakTarget(_item.target);

  Future<void> _onTap(int n) async {
    if (_solved || _wrong.contains(n)) return;
    if (n == _count) {
      setState(() => _solved = true);
      if (!_missed) _correct++;
      _results[_item.id] = !_missed;
      await _audio.effect(Sfx.correct);
      // Heceleri tek tek okur: "Ba – na – ne".
      for (final s in _item.syllableList) {
        if (!mounted) return;
        await _audio.speakTarget(s);
      }
      await _audio.speakTarget(_item.target);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      if (_round + 1 >= _queue.length) {
        widget.onDone(ActivityResult(_correct, _queue.length, _results));
        return;
      }
      setState(() {
        _round++;
        _wrong.clear();
        _shakes.clear();
        _missed = false;
        _solved = false;
      });
      await _speakWord();
    } else {
      setState(() {
        _missed = true;
        _wrong.add(n);
        _shakes[n] = (_shakes[n] ?? 0) + 1;
      });
      await _audio.effect(Sfx.wrong);
      await _speakWord();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = math.min(220.0, MediaQuery.sizeOf(context).shortestSide * 0.32);
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        const SizedBox(height: AppSizes.gap),
        PictureCard(key: ValueKey(_item.id), emoji: _item.emoji, size: size, onTap: _speakWord),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: AnimatedOpacity(
            opacity: _solved ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: SyllableWord(syllables: _item.syllableList),
          ),
        ),
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 20,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                for (final n in _options)
                  Shake(
                    trigger: _shakes[n] ?? 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _wrong.contains(n) || (_solved && n != _count) ? 0.3 : 1,
                      child: Semantics(
                        button: true,
                        label: '$n hece',
                        child: GestureDetector(
                          onTap: () => _onTap(n),
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 110, minHeight: 80),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _solved && n == _count ? AppColors.islands[1] : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 5))],
                            ),
                            child: Text('👏' * n, style: const TextStyle(fontSize: 36)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: BigButton(
            emoji: '🔊',
            color: AppColors.star,
            semanticLabel: 'Tekrar dinle',
            onTap: _speakWord,
          ),
        ),
      ],
    );
  }
}

/// Heceleri sırayla mavi/kırmızı yazar (Alman okullarındaki hece yöntemi).
class SyllableWord extends StatelessWidget {
  const SyllableWord({super.key, required this.syllables, this.fontSize = 36});

  final List<String> syllables;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < syllables.length; i++)
            TextSpan(
              text: syllables[i],
              style: TextStyle(color: i.isEven ? AppColors.der : AppColors.die),
            ),
        ],
      ),
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
    );
  }
}
