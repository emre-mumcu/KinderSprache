import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/speech/similarity.dart';
import '../../../core/speech/speech_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/picture_card.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

enum _Phase { idle, listening, success, close, retry }

/// "Söyle": çocuk ifadeyi duyar ve mikrofona tekrar eder.
/// Değerlendirme esnektir (benzerlik ≥ 0.6 doğru, 0.4–0.6 "Fast!").
/// 3 denemeden sonra her durumda övgüyle geçilir. Çocuk sesini tanımak motorlar
/// için zor olduğundan bu aktivite yıldız puanını etkilemez ve atlanabilir.
class SpeakActivity extends StatefulWidget {
  const SpeakActivity({super.key, required this.lesson, required this.onDone});

  static const rounds = 4;

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<SpeakActivity> createState() => _SpeakActivityState();
}

class _SpeakActivityState extends State<SpeakActivity> {
  late final List<ContentItem> _queue = ([
    ...widget.lesson.items,
  ]..shuffle(math.Random())).take(SpeakActivity.rounds).toList();
  late AudioService _audio;
  late SpeechService _speech;
  bool _started = false;

  int _round = 0;
  int _attempts = 0;
  _Phase _phase = _Phase.idle;

  ContentItem get _item => _queue[_round];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _audio = scope.audio;
    _speech = scope.speech;
    if (!_started) {
      _started = true;
      _intro();
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }

  Future<void> _intro() async {
    final ok = await _speech.init();
    if (!mounted) return;
    if (!ok) {
      // Mikrofon izni yok veya platform desteklemiyor → aktiviteyi atla.
      widget.onDone(const ActivityResult(0, 0));
      return;
    }
    await _audio.speak('Dinle, sonra mikrofona dokun ve söyle.', lang: 'tr');
    if (mounted) await _speakTarget();
  }

  Future<void> _speakTarget() => _audio.speakTarget(_item.target);

  Future<void> _onMic() async {
    if (_phase == _Phase.listening) {
      await _speech.cancel();
      return;
    }
    if (_phase == _Phase.success) return;
    await _audio.stop();
    setState(() => _phase = _Phase.listening);
    final heard = await _speech.listenOnce(lang: _audio.targetLang);
    if (!mounted) return;
    final score = bestSimilarity(_item.target, heard);
    _attempts++;

    if (score >= 0.6 || _attempts >= 3) {
      setState(() => _phase = _Phase.success);
      await _audio.effect(Sfx.correct);
      await _audio.speakTarget(score >= 0.6 ? _audio.phrases.randomPraise() : _audio.phrases.wellDone);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      _next();
    } else if (score >= 0.4) {
      setState(() => _phase = _Phase.close);
      await _audio.effect(Sfx.wrong);
      await _audio.speakTarget(_audio.phrases.almost);
    } else {
      setState(() => _phase = _Phase.retry);
      if (heard.isEmpty) {
        await _audio.speak('Seni duyamadım. Bir daha dene.', lang: 'tr');
      } else {
        await _audio.speakTarget(_audio.phrases.listenCarefully);
        if (mounted) await _speakTarget();
      }
    }
  }

  void _next() {
    if (!mounted) return;
    _speech.cancel();
    if (_round + 1 >= _queue.length) {
      widget.onDone(const ActivityResult(0, 0));
      return;
    }
    setState(() {
      _round++;
      _attempts = 0;
      _phase = _Phase.idle;
    });
    _speakTarget();
  }

  String get _feedbackEmoji => switch (_phase) {
    _Phase.idle => '',
    _Phase.listening => '👂',
    _Phase.success => '🌟',
    _Phase.close => '🙂',
    _Phase.retry => '🔁',
  };

  @override
  Widget build(BuildContext context) {
    final cardSize = math.min(260.0, MediaQuery.sizeOf(context).height * 0.38);
    final listening = _phase == _Phase.listening;
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        Expanded(
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PictureCard(
                  key: ValueKey(_item.id),
                  emoji: _item.emoji,
                  caption: _item.target,
                  article: _item.article,
                  size: cardSize,
                  highlight: _phase == _Phase.success ? AppColors.success : null,
                  onTap: _speakTarget,
                ),
                const SizedBox(width: 32),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BigButton(
                      emoji: '🔊',
                      color: AppColors.star,
                      semanticLabel: 'Dinle',
                      onTap: listening ? null : _speakTarget,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 72,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _feedbackEmoji,
                          key: ValueKey(_phase),
                          style: const TextStyle(fontSize: 56),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            const SizedBox(width: 88),
            const Spacer(),
            _PulsingMic(listening: listening, onTap: _onMic),
            const Spacer(),
            BigButton(
              emoji: '⏭️',
              color: Colors.grey.shade300,
              semanticLabel: 'Atla',
              onTap: listening ? null : _next,
            ),
          ],
        ),
      ],
    );
  }
}

/// Dinlerken nabız gibi atan büyük mikrofon butonu.
class _PulsingMic extends StatefulWidget {
  const _PulsingMic({required this.listening, required this.onTap});

  final bool listening;
  final VoidCallback onTap;

  @override
  State<_PulsingMic> createState() => _PulsingMicState();
}

class _PulsingMicState extends State<_PulsingMic> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didUpdateWidget(_PulsingMic old) {
    super.didUpdateWidget(old);
    if (widget.listening && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!widget.listening) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.12).animate(_c),
      child: BigButton(
        emoji: widget.listening ? '⏹️' : '🎤',
        size: 130,
        color: widget.listening ? AppColors.secondary : AppColors.primary,
        semanticLabel: widget.listening ? 'Dinlemeyi durdur' : 'Konuş',
        onTap: widget.onTap,
      ),
    );
  }
}
