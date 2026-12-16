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

/// "Doğru mu?": bir resim gösterilir, bir ifade okunur; çocuk 👍 veya 👎 seçer.
/// Yanlışta doğru ifade gösterilip okunur, sonra sonraki tura geçilir.
class TrueFalseActivity extends StatefulWidget {
  const TrueFalseActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<TrueFalseActivity> createState() => _TrueFalseActivityState();
}

class _TrueFalseActivityState extends State<TrueFalseActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _queue = [...widget.lesson.items]..shuffle(_rnd);
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late bool _isTrue;
  late ContentItem _spoken;
  bool _busy = false;
  bool _revealed = false;
  int _shake = 0;
  final Map<String, bool> _results = {};

  ContentItem get _picture => _queue[_round];

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    if (!_started) {
      _started = true;
      _intro();
    }
  }

  void _setupRound() {
    final others = widget.lesson.items.where((i) => i.id != _picture.id).toList();
    _isTrue = others.isEmpty || _rnd.nextBool();
    _spoken = _isTrue ? _picture : others[_rnd.nextInt(others.length)];
    _revealed = false;
    _busy = false;
  }

  Future<void> _intro() async {
    await _audio.speak('Resme bak ve dinle. Doğru mu?', lang: 'tr');
    if (mounted) await _speakStatement();
  }

  Future<void> _speakStatement() => _audio.speak(_spoken.target, lang: 'de');

  Future<void> _answer(bool saysTrue) async {
    if (_busy) return;
    setState(() => _busy = true);
    _results[_picture.id] = saysTrue == _isTrue;
    if (saysTrue == _isTrue) {
      _correct++;
      setState(() => _revealed = true);
      await _audio.effect(Sfx.correct);
      await _audio.speak(randomPraise(), lang: 'de');
    } else {
      setState(() {
        _shake++;
        _revealed = true;
      });
      await _audio.effect(Sfx.wrong);
      await _audio.speak(_picture.target, lang: 'de');
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    if (_round + 1 >= _queue.length) {
      widget.onDone(ActivityResult(_correct, _queue.length, _results));
    } else {
      setState(() {
        _round++;
        _setupRound();
      });
      _speakStatement();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardSize = math.min(280.0, MediaQuery.sizeOf(context).height * 0.42);
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        Expanded(
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Shake(
                  trigger: _shake,
                  child: PictureCard(
                    key: ValueKey(_picture.id),
                    emoji: _picture.emoji,
                    size: cardSize,
                    caption: _revealed ? _picture.target : null,
                    highlight: _revealed ? AppColors.success : null,
                    onTap: _speakStatement,
                  ),
                ),
                const SizedBox(width: 32),
                BigButton(
                  emoji: '🔊',
                  color: AppColors.star,
                  size: 96,
                  semanticLabel: 'Tekrar dinle',
                  onTap: _speakStatement,
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            BigButton(
              emoji: '👍',
              size: 120,
              color: AppColors.success,
              semanticLabel: 'Doğru',
              onTap: _busy ? null : () => _answer(true),
            ),
            BigButton(
              emoji: '👎',
              size: 120,
              color: AppColors.islands[4],
              semanticLabel: 'Yanlış',
              onTap: _busy ? null : () => _answer(false),
            ),
          ],
        ),
      ],
    );
  }
}
