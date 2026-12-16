import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';
import '../lesson/lesson_player.dart';

/// Tema ekranı: dersler büyük numaralı butonlar olarak listelenir.
class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key, required this.topic, this.pool = const []});

  final Topic topic;

  /// Seviyedeki tüm öğeler (çeldirici gerektiren oyunlar için).
  final List<ContentItem> pool;

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  static const _numbers = ['1️⃣', '2️⃣', '3️⃣', '4️⃣', '5️⃣', '6️⃣', '7️⃣', '8️⃣', '9️⃣'];
  bool _spoken = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spoken) {
      _spoken = true;
      AppScope.of(context).audio.speak(widget.topic.titleTarget, lang: 'de');
    }
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final scope = AppScope.of(context);
    final audio = scope.audio;
    final progress = scope.progress;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gap),
          child: Column(
            children: [
              Row(
                children: [
                  BigButton(
                    emoji: '⬅️',
                    size: 64,
                    color: Colors.grey.shade300,
                    semanticLabel: 'Geri',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: AppSizes.gap),
                  Flexible(
                    child: GestureDetector(
                      onTap: () => audio.speak(topic.titleTarget, lang: 'de'),
                      child: Text(
                        '${topic.icon}  ${topic.titleTarget}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: ListenableBuilder(
                    listenable: progress,
                    builder: (context, _) => Wrap(
                      spacing: 40,
                      runSpacing: 24,
                      children: [
                        for (var i = 0; i < topic.lessons.length; i++)
                          _LessonButton(
                            number: _numbers[i % _numbers.length],
                            color: AppColors.islands[i % AppColors.islands.length],
                            stars: progress.starsFor(topic.lessons[i].id),
                            // Ders, bir öncekini bitirince açılır.
                            locked:
                                !progress.settings.unlockAll &&
                                i > 0 &&
                                !progress.isCompleted(topic.lessons[i - 1].id),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LessonPlayer(lesson: topic.lessons[i], topic: topic, pool: widget.pool),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Mascot(message: "Los geht's!"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonButton extends StatelessWidget {
  const _LessonButton({
    required this.number,
    required this.color,
    required this.stars,
    required this.locked,
    required this.onTap,
  });

  final String number;
  final Color color;
  final int stars;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BigButton(
            emoji: locked ? '🔒' : number,
            size: 130,
            color: color,
            semanticLabel: locked ? 'Kilitli ders' : 'Ders',
            onTap: locked ? null : onTap,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var s = 0; s < 3; s++)
                Opacity(
                  opacity: s < stars ? 1 : 0.2,
                  child: const Text('⭐', style: TextStyle(fontSize: 28)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
