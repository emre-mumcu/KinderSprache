import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/emoji.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Boşluk doldur" (Lückentext): cümlede bir kelime boştur; üç seçenekten
/// doğrusu seçilir. Doğru cevaptan sonra cümle tamamlanır ve okunur.
class GapFillActivity extends StatefulWidget {
  const GapFillActivity({super.key, required this.lesson, required this.onDone});

  static const rounds = 5;

  final Lesson lesson;
  final ActivityDone onDone;

  static bool canPlay(Lesson l) => l.items.where((i) => i.gap != null).length >= 2;

  /// Kelimeyi noktalama işaretlerinden arındırır ("Hause," → "Hause").
  static String core(String w) => w.replaceAll(RegExp(r'[.,!?;:„“"–]'), '');

  @override
  State<GapFillActivity> createState() => _GapFillActivityState();
}

class _GapFillActivityState extends State<GapFillActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _queue =
      (widget.lesson.items.where((i) => i.gap != null).toList()..shuffle(_rnd))
          .take(GapFillActivity.rounds)
          .toList();
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late List<String> _options;
  final Set<String> _wrong = {};
  final Map<String, int> _shakes = {};
  bool _missed = false;
  bool _solved = false;
  final Map<String, bool> _results = {};

  ContentItem get _item => _queue[_round];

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
      _audio.speak('Boşluğa doğru kelimeyi koy.', lang: 'tr');
    }
  }

  void _setupRound() {
    _options = [_item.gap!, ..._item.gapOptions]..shuffle(_rnd);
    _wrong.clear();
    _shakes.clear();
    _missed = false;
    _solved = false;
  }

  Future<void> _onTap(String option) async {
    if (_solved || _wrong.contains(option)) return;
    if (option == _item.gap) {
      setState(() => _solved = true);
      if (!_missed) _correct++;
      _results[_item.id] = !_missed;
      await _audio.effect(Sfx.correct);
      await _audio.speak(_item.target, lang: 'de');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      if (_round + 1 >= _queue.length) {
        widget.onDone(ActivityResult(_correct, _queue.length, _results));
        return;
      }
      setState(() {
        _round++;
        _setupRound();
      });
    } else {
      setState(() {
        _missed = true;
        _wrong.add(option);
        _shakes[option] = (_shakes[option] ?? 0) + 1;
      });
      await _audio.effect(Sfx.wrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = _item.target.split(' ');
    var gapShown = false; // aynı kelime iki kez geçerse yalnızca ilki boş
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        const SizedBox(height: AppSizes.gap),
        Emoji(_item.emoji, size: 96),
        const SizedBox(height: AppSizes.gap),
        // Cümle: boşluk kutusu veya yerleşmiş kelime
        Wrap(
          spacing: 8,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final w in words)
              if (!gapShown && GapFillActivity.core(w) == _item.gap && (gapShown = true))
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  constraints: const BoxConstraints(minWidth: 90),
                  decoration: BoxDecoration(
                    color: _solved ? AppColors.islands[1] : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _solved ? AppColors.success : AppColors.secondary, width: 3),
                  ),
                  child: Text(
                    _solved ? w : '?',
                    textAlign: TextAlign.center,
                    style: text.headlineMedium?.copyWith(fontSize: 28),
                  ),
                )
              else
                Text(w, style: text.headlineMedium?.copyWith(fontSize: 28)),
          ],
        ),
        if (_solved && AppScope.of(context).progress.settings.turkishHints)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_item.source, style: TextStyle(color: Colors.grey.shade600, fontSize: 18)),
          ),
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 20,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                for (final o in _options)
                  Shake(
                    trigger: _shakes[o] ?? 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _wrong.contains(o) || (_solved && o != _item.gap) ? 0.3 : 1,
                      child: GestureDetector(
                        onTap: () => _onTap(o),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 120, minHeight: 72),
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _solved && o == _item.gap ? AppColors.islands[1] : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 5))],
                          ),
                          child: Text(o, style: text.headlineMedium?.copyWith(fontSize: 28)),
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
            semanticLabel: 'Cümleyi dinle',
            // Cevabı ele vermemek için cümle yalnızca çözüldükten sonra okunur.
            onTap: _solved ? () => _audio.speak(_item.target, lang: 'de') : null,
          ),
        ),
      ],
    );
  }
}
