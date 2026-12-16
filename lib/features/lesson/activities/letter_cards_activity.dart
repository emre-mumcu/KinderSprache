import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/emoji.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// Harfle tanışma: büyük ve küçük harf, "M wie Maus" ve o harfle başlayan resimler.
/// Puanlanmaz (öğrenme adımı).
class LetterCardsActivity extends StatefulWidget {
  const LetterCardsActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<LetterCardsActivity> createState() => _LetterCardsActivityState();
}

class _LetterCardsActivityState extends State<LetterCardsActivity> {
  int _index = 0;
  bool _started = false;
  late AudioService _audio;

  List<Letter> get _letters => widget.lesson.letters;
  Letter get _letter => _letters[_index];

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
    await _audio.speak('Harfi dinle. Resimlere dokun.', lang: 'tr');
    if (mounted) await _speakLetter();
  }

  Future<void> _speakLetter() => _audio.speakTarget(_letter.say);

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0) return;
    if (next >= _letters.length) {
      widget.onDone(const ActivityResult(0, 0));
      return;
    }
    setState(() => _index = next);
    _speakLetter();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.lesson.wordsFor(_letter);
    return Column(
      children: [
        ItemDots(count: _letters.length, current: _index),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _speakLetter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                      child: LetterTile(key: ValueKey(_letter.upper), letter: _letter),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final w in words)
                        GestureDetector(
                          onTap: () => _audio.speakTarget(w.target),
                          child: Container(
                            width: 150,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 5))],
                            ),
                            child: Column(
                              children: [
                                Emoji(w.emoji, size: 72),
                                const SizedBox(height: 6),
                                InitialHighlight(word: w.target),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Opacity(
              opacity: _index == 0 ? 0.3 : 1,
              child: BigButton(
                emoji: '⬅️',
                color: AppColors.secondary,
                semanticLabel: 'Önceki',
                onTap: _index == 0 ? null : () => _go(-1),
              ),
            ),
            BigButton(emoji: '🔊', color: AppColors.star, semanticLabel: 'Tekrar dinle', onTap: _speakLetter),
            BigButton(
              emoji: _index == _letters.length - 1 ? '🏁' : '➡️',
              color: AppColors.success,
              semanticLabel: 'Sonraki',
              onTap: () => _go(1),
            ),
          ],
        ),
      ],
    );
  }
}

/// Büyük kart: "M m".
class LetterTile extends StatelessWidget {
  const LetterTile({super.key, required this.letter, this.size = 160});

  final Letter letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * 0.2, vertical: size * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.primary, width: 4),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: letter.upper),
            const TextSpan(text: ' '),
            TextSpan(text: letter.lower),
          ],
        ),
        style: TextStyle(
          fontSize: size * 0.7,
          fontWeight: FontWeight.w700,
          color: AppColors.die,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Kelimenin ilk harfi renkli: "**M**aus".
class InitialHighlight extends StatelessWidget {
  const InitialHighlight({super.key, required this.word, this.fontSize = 26});

  final String word;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: word.substring(0, 1),
            style: const TextStyle(color: AppColors.die, fontWeight: FontWeight.w700),
          ),
          TextSpan(text: word.substring(1)),
        ],
      ),
      style: TextStyle(fontSize: fontSize, color: AppColors.text),
    );
  }
}
