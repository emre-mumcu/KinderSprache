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
import 'letter_cards_activity.dart' show LetterTile;

/// "Ne ile başlıyor?" (Anlaut): bir harf gösterilir, o harfle başlayan resim seçilir.
/// Yanlış resme dokununca o kelime okunur ki çocuk ilk sesi duysun.
class InitialSoundActivity extends StatefulWidget {
  const InitialSoundActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  static bool canPlay(Lesson l) => l.letters.length >= 2;

  @override
  State<InitialSoundActivity> createState() => _InitialSoundActivityState();
}

class _InitialSoundActivityState extends State<InitialSoundActivity> {
  final _rnd = math.Random();
  late final List<Letter> _rounds = () {
    final r = [...widget.lesson.letters]..shuffle(_rnd);
    while (r.length < 4) {
      r.add(widget.lesson.letters[_rnd.nextInt(widget.lesson.letters.length)]);
    }
    return r.take(6).toList();
  }();
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late ContentItem _answer;
  late List<ContentItem> _options;
  final Set<String> _wrong = {};
  final Map<String, int> _shakes = {};
  bool _missed = false;
  bool _solved = false;
  final Map<String, bool> _results = {};

  Letter get _letter => _rounds[_round];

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

  Future<void> _intro() async {
    await _audio.speak('Hangi resim bu harfle başlıyor?', lang: 'tr');
    if (mounted) await _ask();
  }

  Future<void> _ask() => _audio.speakTarget('Was beginnt mit ${_letter.upper}?');

  void _setupRound() {
    final words = widget.lesson.wordsFor(_letter);
    // Örnek kelime ("M wie Maus") kartta zaten duyuldu; mümkünse başka bir kelime sor.
    final pool = words.length > 1 ? words.sublist(1) : words;
    _answer = pool[_rnd.nextInt(pool.length)];
    final others = widget.lesson.items.where((i) => !i.target.startsWith(_letter.upper)).toList()
      ..shuffle(_rnd);
    // Çeldiriciler farklı harflerle başlasın.
    final distractors = <ContentItem>[];
    for (final o in others) {
      if (distractors.every((d) => d.target[0] != o.target[0])) distractors.add(o);
      if (distractors.length == 2) break;
    }
    _options = [_answer, ...distractors]..shuffle(_rnd);
    _wrong.clear();
    _shakes.clear();
    _missed = false;
    _solved = false;
  }

  Future<void> _onTap(ContentItem item) async {
    if (_solved || _wrong.contains(item.id)) return;
    if (item.id == _answer.id) {
      setState(() => _solved = true);
      if (!_missed) _correct++;
      _results[_answer.id] = !_missed;
      await _audio.effect(Sfx.correct);
      await _audio.speakTarget(item.target);
      await _audio.speakTarget(_audio.phrases.randomPraise());
      if (!mounted) return;
      if (_round + 1 >= _rounds.length) {
        widget.onDone(ActivityResult(_correct, _rounds.length, _results));
        return;
      }
      setState(() {
        _round++;
        _setupRound();
      });
      await _ask();
    } else {
      setState(() {
        _missed = true;
        _wrong.add(item.id);
        _shakes[item.id] = (_shakes[item.id] ?? 0) + 1;
      });
      await _audio.effect(Sfx.wrong);
      await _audio.speakTarget(item.target); // "Tomate" → T ile başladığını duyar
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = math.min(200.0, MediaQuery.sizeOf(context).shortestSide * 0.28);
    return Column(
      children: [
        ItemDots(count: _rounds.length, current: _round),
        const SizedBox(height: AppSizes.gap),
        GestureDetector(
          onTap: _ask,
          child: LetterTile(letter: _letter, size: 110),
        ),
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                for (final o in _options)
                  Shake(
                    trigger: _shakes[o.id] ?? 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _wrong.contains(o.id) ? 0.35 : 1,
                      child: PictureCard(
                        emoji: o.emoji,
                        // Çözülünce yazılışı (ilk harf vurgulu) görünür.
                        caption: _solved && o.id == _answer.id ? o.target : null,
                        size: size,
                        highlight: _solved && o.id == _answer.id ? AppColors.success : null,
                        onTap: () => _onTap(o),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: BigButton(emoji: '🔊', color: AppColors.star, semanticLabel: 'Tekrar dinle', onTap: _ask),
        ),
      ],
    );
  }
}
