import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/emoji.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/picture_card.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Dinle-Seç": Almanca ifade duyulur, resimlerden doğrusu seçilir.
/// Seçenek sayısı turlarla artar (2 → 3 → 4). Yanlışta kart sallanır ve
/// soluklaşır, ifade tekrar okunur; çocuk doğruyu bulana kadar dener.
class ListenChooseActivity extends StatefulWidget {
  const ListenChooseActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<ListenChooseActivity> createState() => _ListenChooseActivityState();
}

class _ListenChooseActivityState extends State<ListenChooseActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _queue = [...widget.lesson.items]..shuffle(_rnd);
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late List<ContentItem> _options;
  final Set<String> _wrong = {};
  final Map<String, int> _shakes = {};
  final Map<String, bool> _results = {};
  bool _missed = false;
  bool _solved = false;

  ContentItem get _target => _queue[_round];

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
    final want = _round < 2 ? 2 : (_round < 4 ? 3 : 4);
    final n = math.min(want, widget.lesson.items.length);
    final others = widget.lesson.items.where((i) => i.id != _target.id).toList()..shuffle(_rnd);
    _options = [_target, ...others.take(n - 1)]..shuffle(_rnd);
    _wrong.clear();
    _shakes.clear();
    _missed = false;
    _solved = false;
  }

  Future<void> _intro() async {
    await _audio.speak('Dinle ve doğru resme dokun.', lang: 'tr');
    if (mounted) await _speakPrompt();
  }

  /// İsimlerde "Wo ist der Stift?" sorusu, diğerlerinde ifadenin kendisi.
  String get _promptText =>
      _target.prompt ?? (_target.article != null ? 'Wo ist ${_target.target}?' : _target.target);

  Future<void> _speakPrompt() => _audio.speak(_promptText, lang: 'de');

  Future<void> _onTap(ContentItem item) async {
    if (_solved || _wrong.contains(item.id)) return;
    if (item.id == _target.id) {
      setState(() => _solved = true);
      if (!_missed) _correct++;
      _results[_target.id] = !_missed;
      await _audio.effect(Sfx.correct);
      await _audio.speak(randomPraise(), lang: 'de');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      if (_round + 1 >= _queue.length) {
        widget.onDone(ActivityResult(_correct, _queue.length, _results));
      } else {
        setState(() {
          _round++;
          _setupRound();
        });
        _speakPrompt();
      }
    } else {
      setState(() {
        _missed = true;
        _wrong.add(item.id);
        _shakes[item.id] = (_shakes[item.id] ?? 0) + 1;
      });
      await _audio.effect(Sfx.wrong);
      await _audio.speak('Nochmal!', lang: 'de');
      if (mounted && !_solved) await _speakPrompt();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final cardSize = math.min(
      math.min(230.0, height * 0.42),
      (width - 2 * AppSizes.gap - (_options.length - 1) * 24) / _options.length,
    );
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        const SizedBox(height: AppSizes.gap),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Emoji('🦊', size: 64),
            const SizedBox(width: AppSizes.gap),
            BigButton(
              emoji: '🔊',
              color: AppColors.star,
              size: 96,
              semanticLabel: 'Dinle',
              onTap: _speakPrompt,
            ),
          ],
        ),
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
                      opacity: _wrong.contains(o.id) || (_solved && o.id != _target.id) ? 0.3 : 1,
                      child: PictureCard(
                        emoji: o.emoji,
                        size: cardSize,
                        caption: _solved && o.id == _target.id ? o.target : null,
                        highlight: _solved && o.id == _target.id ? AppColors.success : null,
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
