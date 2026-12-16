import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/audio/audio_service.dart';
import '../../core/speech/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../rewards/reward_screen.dart';
import 'activities/flashcard_activity.dart';
import 'activities/listen_choose_activity.dart';
import 'activities/memory_activity.dart';
import 'activities/scene_activity.dart';
import 'activities/speak_activity.dart';
import 'activities/true_false_activity.dart';
import 'activity.dart';

/// Bir dersin aktivitelerini sırayla oynatır, sonunda yıldızları kaydeder
/// ve ödül ekranını gösterir.
class LessonPlayer extends StatefulWidget {
  const LessonPlayer({super.key, required this.lesson});

  final Lesson lesson;

  /// Henüz yazılmamış aktiviteler (ör. Seviye 2 oyunları) atlanır.
  static const supported = {'flashcard', 'listen_choose', 'memory', 'true_false', 'scene', 'speak'};

  @override
  State<LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends State<LessonPlayer> {
  late final List<String> _plan = () {
    final p = widget.lesson.activities
        .where(LessonPlayer.supported.contains)
        .where((a) => a != 'scene' || widget.lesson.scenes.isNotEmpty)
        .toList();
    return p.isEmpty ? ['flashcard'] : p;
  }();

  int _step = 0;
  int _correct = 0;
  int _total = 0;
  late AudioService _audio;
  late SpeechService _speech;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    _speech = AppScope.of(context).speech;
  }

  Future<void> _onDone(ActivityResult r) async {
    _correct += r.correct;
    _total += r.total;
    if (_step + 1 < _plan.length) {
      setState(() => _step++);
      return;
    }
    final stars = starsForScore(_correct, _total);
    final scope = AppScope.of(context);
    await scope.progress.recordLesson(widget.lesson.id, stars);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RewardScreen(
          stars: stars,
          onReplay: (ctx) =>
              Navigator.of(ctx)
                  .pushReplacement(MaterialPageRoute(builder: (_) => LessonPlayer(lesson: widget.lesson))),
        ),
      ),
    );
  }

  Widget _buildActivity() {
    final lesson = widget.lesson;
    return switch (_plan[_step]) {
      'listen_choose' => ListenChooseActivity(lesson: lesson, onDone: _onDone),
      'true_false' => TrueFalseActivity(lesson: lesson, onDone: _onDone),
      'memory' => MemoryActivity(lesson: lesson, onDone: _onDone),
      'scene' => SceneActivity(lesson: lesson, onDone: _onDone),
      'speak' => SpeakActivity(lesson: lesson, onDone: _onDone),
      _ => FlashcardActivity(lesson: lesson, onDone: _onDone),
    };
  }

  @override
  Widget build(BuildContext context) {
    // Ses yalnızca çocuk dersten çıkınca durdurulur; dispose'da durdurmak
    // ödül ekranının sesini keserdi.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _audio.stop();
          _speech.cancel();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.gap),
            child: Column(
              children: [
                Row(
                  children: [
                    BigButton(
                      emoji: '✖️',
                      size: 64,
                      color: Colors.grey.shade300,
                      semanticLabel: 'Kapat',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: _StepBar(count: _plan.length, current: _step),
                    ),
                    const SizedBox(width: 64),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: KeyedSubtree(key: ValueKey(_step), child: _buildActivity()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ders içindeki aktivite adımları: dolan bir ilerleme çubuğu.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: current / count),
          duration: const Duration(milliseconds: 400),
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 20,
            backgroundColor: Colors.grey.shade300,
            color: AppColors.success,
          ),
        ),
      ),
    );
  }
}
