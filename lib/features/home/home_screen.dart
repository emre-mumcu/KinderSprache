import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/star_counter.dart';
import '../topic/topic_screen.dart';

/// Seviye haritası: temalar yatay kaydırılan "adalar" olarak gösterilir.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _level = 1;
  Future<LevelContent>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= AppScope.of(context).content.loadLevel(_level);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = AppScope.of(context).progress;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gap),
          child: Column(
            children: [
              Row(
                children: [
                  ListenableBuilder(
                    listenable: progress,
                    builder: (_, _) => StarCounter(stars: progress.totalStars),
                  ),
                  const Spacer(),
                  Text('Seviye $_level', style: text.headlineMedium),
                  const Spacer(),
                  BigButton(
                    emoji: '⚙️',
                    size: 64,
                    color: Colors.grey.shade300,
                    semanticLabel: 'Ebeveyn alanı',
                    onTap: () {}, // Faz 6: ebeveyn kapısı
                  ),
                ],
              ),
              Expanded(
                child: FutureBuilder<LevelContent>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return Center(child: Text('İçerik yüklenemedi:\n${snap.error}'));
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final topics = snap.data!.topics;
                    // Tema, bir önceki temanın tüm dersleri bitince açılır.
                    bool locked(int i) =>
                        i > 0 && !topics[i - 1].lessons.every((l) => progress.isCompleted(l.id));
                    return ListenableBuilder(
                      listenable: progress,
                      builder: (_, _) => Center(
                        child: SizedBox(
                          height: 240,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
                            itemCount: topics.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 28),
                            itemBuilder: (context, i) => _TopicIsland(
                              topic: topics[i],
                              color: AppColors.islands[i % AppColors.islands.length],
                              locked: locked(i),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  const Expanded(child: Mascot(message: 'Hallo! Komm, wir spielen!')),
                  BigButton(
                    emoji: '📒',
                    color: AppColors.secondary,
                    semanticLabel: 'Çıkartma albümü',
                    onTap: () {}, // Faz 6: albüm
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicIsland extends StatelessWidget {
  const _TopicIsland({required this.topic, required this.color, required this.locked});

  final Topic topic;
  final Color color;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BigButton(
            emoji: locked ? '🔒' : topic.icon,
            size: 150,
            color: color,
            semanticLabel: topic.titleSource,
            onTap: locked
                ? null
                : () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => TopicScreen(topic: topic))),
          ),
          const SizedBox(height: 12),
          Text(topic.titleSource, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
