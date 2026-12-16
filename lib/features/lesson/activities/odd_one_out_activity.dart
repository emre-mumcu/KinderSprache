import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/picture_card.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Farklı olan": 3 kart bu temadan, 1 kart başka bir temadan. Uymayanı bul.
class OddOneOutActivity extends StatefulWidget {
  const OddOneOutActivity({super.key, required this.lesson, required this.others, required this.onDone});

  static const rounds = 4;

  final Lesson lesson;

  /// Başka temalardan çeldiriciler.
  final List<ContentItem> others;
  final ActivityDone onDone;

  static bool canPlay(Lesson l, List<ContentItem> others) => l.items.length >= 3 && others.length >= rounds;

  @override
  State<OddOneOutActivity> createState() => _OddOneOutActivityState();
}

class _OddOneOutActivityState extends State<OddOneOutActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _odds = ([
    ...widget.others,
  ]..shuffle(_rnd)).take(OddOneOutActivity.rounds).toList();
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late List<ContentItem> _options;
  final Set<String> _wrong = {};
  final Map<String, int> _shakes = {};
  bool _missed = false;
  bool _solved = false;

  ContentItem get _odd => _odds[_round];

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
    final same = ([...widget.lesson.items]..shuffle(_rnd)).take(3);
    _options = [...same, _odd]..shuffle(_rnd);
    _wrong.clear();
    _shakes.clear();
    _missed = false;
    _solved = false;
  }

  Future<void> _intro() async {
    await _audio.speak('Hangisi diğerlerine benzemiyor?', lang: 'tr');
    if (mounted) await _audio.speak('Was passt nicht?', lang: 'de');
  }

  Future<void> _onTap(ContentItem item) async {
    if (_solved || _wrong.contains(item.id)) return;
    if (item.id == _odd.id) {
      setState(() => _solved = true);
      if (!_missed) _correct++;
      await _audio.speak(item.target, lang: 'de');
      await _audio.effect(Sfx.correct);
      await _audio.speak(randomPraise(), lang: 'de');
      if (!mounted) return;
      if (_round + 1 >= _odds.length) {
        widget.onDone(ActivityResult(_correct, _odds.length));
        return;
      }
      setState(() {
        _round++;
        _setupRound();
      });
      _audio.speak('Was passt nicht?', lang: 'de');
    } else {
      setState(() {
        _missed = true;
        _wrong.add(item.id);
        _shakes[item.id] = (_shakes[item.id] ?? 0) + 1;
      });
      await _audio.effect(Sfx.wrong);
      await _audio.speak(item.target, lang: 'de');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final cardSize = math.min(
      math.min(210.0, size.height * 0.38),
      (size.width - 2 * AppSizes.gap - 3 * 24) / 4,
    );
    return Column(
      children: [
        ItemDots(count: _odds.length, current: _round),
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 24,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: [
                for (final o in _options)
                  Shake(
                    trigger: _shakes[o.id] ?? 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: _wrong.contains(o.id) ? 0.4 : 1,
                      child: PictureCard(
                        emoji: o.emoji,
                        caption: o.target,
                        size: cardSize,
                        highlight: _solved && o.id == _odd.id ? AppColors.success : null,
                        onTap: () => _onTap(o),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
