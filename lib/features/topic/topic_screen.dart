import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';
import '../lesson/activities/flashcard_activity.dart';

/// Tema ekranı: dersler büyük numaralı butonlar olarak listelenir.
class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key, required this.topic});

  final Topic topic;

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
    final audio = AppScope.of(context).audio;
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
                      child: Text('${topic.icon}  ${topic.titleTarget}',
                          style: Theme.of(context).textTheme.headlineMedium),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: Wrap(
                    spacing: 40,
                    runSpacing: 24,
                    children: [
                      for (var i = 0; i < topic.lessons.length; i++)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BigButton(
                              emoji: _numbers[i % _numbers.length],
                              size: 130,
                              color: AppColors.islands[i % AppColors.islands.length],
                              semanticLabel: 'Ders ${i + 1}',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => FlashcardActivity(lesson: topic.lessons[i]),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Faz 3: kazanılan yıldızlar
                            const Text('☆☆☆', style: TextStyle(fontSize: 28, color: AppColors.star)),
                          ],
                        ),
                    ],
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
