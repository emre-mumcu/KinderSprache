import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/audio/audio_service.dart';
import '../../core/speech/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../rewards/reward_screen.dart';
import 'activities/article_sort_activity.dart';
import 'activities/flashcard_activity.dart';
import 'activities/gap_fill_activity.dart';
import 'activities/initial_sound_activity.dart';
import 'activities/letter_cards_activity.dart';
import 'activities/listen_choose_activity.dart';
import 'activities/memory_activity.dart';
import 'activities/odd_one_out_activity.dart';
import 'activities/scene_activity.dart';
import 'activities/sentence_build_activity.dart';
import 'activities/speak_activity.dart';
import 'activities/story_activity.dart';
import 'activities/syllables_activity.dart';
import 'activities/trace_activity.dart';
import 'activities/true_false_activity.dart';
import 'activity.dart';

/// Bir dersin aktivitelerini sırayla oynatır; sonunda yıldızları ve öğe
/// sonuçlarını (aralıklı tekrar) kaydeder ve ödül ekranını gösterir.
class LessonPlayer extends StatefulWidget {
  const LessonPlayer({
    super.key,
    required this.lesson,
    this.topic,
    this.pool = const [],
    this.isReview = false,
  });

  final Lesson lesson;

  /// Dersin teması; tema bitince çıkartma vermek için.
  final Topic? topic;

  /// Seviyedeki tüm öğeler (çeldirici gerektiren oyunlar için).
  final List<ContentItem> pool;

  /// "Günün tekrarı": ders yıldızı kaydedilmez.
  final bool isReview;

  /// Henüz yazılmamış aktiviteler atlanır.
  static const supported = {
    'flashcard',
    'listen_choose',
    'memory',
    'true_false',
    'scene',
    'speak',
    'article_sort',
    'sentence_build',
    'odd_one_out',
    'story',
    'gap_fill',
    // Harfler bölümü
    'letter_cards',
    'initial_sound',
    'syllables',
    'trace',
  };

  @override
  State<LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends State<LessonPlayer> {
  List<String>? _plan;
  int _step = 0;
  int _correct = 0;
  int _total = 0;
  final Map<String, bool> _itemResults = {};
  late AudioService _audio;
  late SpeechService _speech;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _audio = scope.audio;
    _speech = scope.speech;
    _plan ??= _buildPlan(scope.progress.settings.speakEnabled);
  }

  List<String> _buildPlan(bool speakEnabled) {
    final lesson = widget.lesson;
    final p = lesson.activities
        .where(LessonPlayer.supported.contains)
        .where((a) => a != 'scene' || lesson.scenes.isNotEmpty)
        .where((a) => a != 'story' || lesson.story.isNotEmpty)
        .where((a) => a != 'gap_fill' || GapFillActivity.canPlay(lesson))
        .where((a) => a != 'letter_cards' || lesson.letters.isNotEmpty)
        .where((a) => a != 'initial_sound' || InitialSoundActivity.canPlay(lesson))
        .where((a) => a != 'syllables' || SyllablesActivity.canPlay(lesson))
        .where((a) => a != 'trace' || TraceActivity.canPlay(lesson))
        .where((a) => a != 'speak' || speakEnabled)
        .where((a) => a != 'article_sort' || ArticleSortActivity.canPlay(lesson))
        .where((a) => a != 'sentence_build' || SentenceBuildActivity.canPlay(lesson))
        .where((a) => a != 'odd_one_out' || OddOneOutActivity.canPlay(lesson, _others))
        .toList();
    return p.isEmpty ? ['flashcard'] : p;
  }

  /// Bu temanın dışındaki öğeler (Farklı olan oyunu için).
  late final List<ContentItem> _others = () {
    final own = {
      for (final l in widget.topic?.lessons ?? [widget.lesson]) ...l.items.map((i) => i.id),
    };
    return widget.pool.where((i) => !own.contains(i.id)).toList();
  }();

  bool _topicDone() {
    final t = widget.topic;
    if (t == null) return false;
    final progress = AppScope.of(context).progress;
    return t.lessons.every((l) => progress.isCompleted(l.id));
  }

  Future<void> _onDone(ActivityResult r) async {
    _correct += r.correct;
    _total += r.total;
    r.items.forEach((id, ok) => _itemResults[id] = (_itemResults[id] ?? true) && ok);
    if (_step + 1 < _plan!.length) {
      setState(() => _step++);
      return;
    }
    final stars = starsForScore(_correct, _total);
    final progress = AppScope.of(context).progress;
    final topicWasDone = _topicDone();
    await progress.recordItems(_itemResults);
    if (!widget.isReview) await progress.recordLesson(widget.lesson.id, stars);
    if (!mounted) return;
    final newSticker = !topicWasDone && _topicDone() ? widget.topic!.icon : null;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RewardScreen(
          stars: stars,
          sticker: newSticker,
          onReplay: (ctx) => Navigator.of(ctx).pushReplacement(
            MaterialPageRoute(
              builder: (_) => LessonPlayer(
                lesson: widget.lesson,
                topic: widget.topic,
                pool: widget.pool,
                isReview: widget.isReview,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivity() {
    final lesson = widget.lesson;
    return switch (_plan![_step]) {
      'listen_choose' => ListenChooseActivity(lesson: lesson, onDone: _onDone),
      'true_false' => TrueFalseActivity(lesson: lesson, onDone: _onDone),
      'memory' => MemoryActivity(lesson: lesson, onDone: _onDone),
      'scene' => SceneActivity(lesson: lesson, onDone: _onDone),
      'speak' => SpeakActivity(lesson: lesson, onDone: _onDone),
      'article_sort' => ArticleSortActivity(lesson: lesson, onDone: _onDone),
      'sentence_build' => SentenceBuildActivity(lesson: lesson, onDone: _onDone),
      'gap_fill' => GapFillActivity(lesson: lesson, onDone: _onDone),
      'letter_cards' => LetterCardsActivity(lesson: lesson, onDone: _onDone),
      'initial_sound' => InitialSoundActivity(lesson: lesson, onDone: _onDone),
      'syllables' => SyllablesActivity(lesson: lesson, onDone: _onDone),
      'trace' => TraceActivity(lesson: lesson, onDone: _onDone),
      'story' => StoryActivity(lesson: lesson, onDone: _onDone),
      'odd_one_out' => OddOneOutActivity(lesson: lesson, others: _others, onDone: _onDone),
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
                      child: _StepBar(count: _plan!.length, current: _step),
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
