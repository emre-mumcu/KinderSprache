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

/// "Sahne": bir karakter (öğretmen, arkadaş…) konuşur; cevap seçenekleri
/// sırayla sesli okunur (okuma bilmeyen çocuk için), çocuk doğru cevabı seçer.
class SceneActivity extends StatefulWidget {
  const SceneActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<SceneActivity> createState() => _SceneActivityState();
}

class _SceneActivityState extends State<SceneActivity> {
  final _rnd = math.Random();
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late List<ContentItem> _options;
  final Set<String> _wrong = {};
  final Map<String, int> _shakes = {};
  final Map<String, bool> _results = {};
  String? _reading; // şu an okunan seçenek
  bool _missed = false;
  bool _solved = false;
  int _token = 0; // eski okuma döngülerini iptal etmek için

  List<Scene> get _scenes => widget.lesson.scenes;
  Scene get _scene => _scenes[_round];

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
    _options = [..._scene.answers]..shuffle(_rnd);
    _wrong.clear();
    _shakes.clear();
    _missed = false;
    _solved = false;
    _reading = null;
  }

  Future<void> _intro() async {
    await _audio.speak('Dinle ve cevap ver.', lang: 'tr');
    if (mounted) await _playScene();
  }

  /// Karakterin cümlesini, ardından seçenekleri vurgulayarak okur.
  Future<void> _playScene() async {
    final token = ++_token;
    await _audio.speak(_scene.target, lang: 'de');
    for (final o in _options) {
      if (!mounted || token != _token || _solved) return;
      if (_wrong.contains(o.id)) continue;
      setState(() => _reading = o.id);
      await _audio.speak(o.target, lang: 'de');
    }
    if (mounted && token == _token) setState(() => _reading = null);
  }

  Future<void> _onTap(ContentItem item) async {
    if (_solved || _wrong.contains(item.id)) return;
    _token++; // okuma döngüsünü durdur
    if (item.id == _scene.correct.id) {
      setState(() {
        _solved = true;
        _reading = null;
      });
      if (!_missed) _correct++;
      _results[_scene.correct.id] = !_missed;
      await _audio.speak(item.target, lang: 'de');
      await _audio.effect(Sfx.correct);
      await _audio.speak(randomPraise(), lang: 'de');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      if (_round + 1 >= _scenes.length) {
        widget.onDone(ActivityResult(_correct, _scenes.length, _results));
      } else {
        setState(() {
          _round++;
          _setupRound();
        });
        _playScene();
      }
    } else {
      setState(() {
        _missed = true;
        _reading = null;
        _wrong.add(item.id);
        _shakes[item.id] = (_shakes[item.id] ?? 0) + 1;
      });
      await _audio.effect(Sfx.wrong);
      await _audio.speak('Nochmal!', lang: 'de');
      if (mounted && !_solved) _playScene();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final cardSize = math.min(
      math.min(190.0, size.height * 0.3),
      (size.width - 2 * AppSizes.gap - (_options.length - 1) * 24) / _options.length,
    );
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        ItemDots(count: _scenes.length, current: _round),
        const SizedBox(height: 8),
        // Konuşan karakter + konuşma balonu
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Emoji(_scene.speaker, size: 84),
            const SizedBox(width: 12),
            Flexible(
              child: GestureDetector(
                onTap: _playScene,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    border: Border.all(color: AppColors.secondary, width: 3),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_scene.picture != null) ...[
                        Emoji(_scene.picture!, size: 56),
                        const SizedBox(width: 12),
                      ],
                      Flexible(child: Text(_scene.target, style: text.titleLarge)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            BigButton(
              emoji: '🔊',
              size: 72,
              color: AppColors.star,
              semanticLabel: 'Dinle',
              onTap: _playScene,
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
                    child: AnimatedScale(
                      scale: _reading == o.id ? 1.08 : 1,
                      duration: const Duration(milliseconds: 150),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 250),
                        opacity: _wrong.contains(o.id) || (_solved && o.id != _scene.correct.id) ? 0.3 : 1,
                        child: PictureCard(
                          emoji: o.emoji,
                          caption: o.target,
                          size: cardSize,
                          highlight: _solved && o.id == _scene.correct.id
                              ? AppColors.success
                              : (_reading == o.id ? AppColors.star : null),
                          onTap: () => _onTap(o),
                        ),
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
