import 'package:material_ui/material_ui.dart';

import '../../content/demo_topics.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/star_counter.dart';
import '../topic/topic_screen.dart';

/// Seviye haritası: temalar yatay kaydırılan "adalar" olarak gösterilir.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gap),
          child: Column(
            children: [
              Row(
                children: [
                  const StarCounter(stars: 0),
                  const Spacer(),
                  Text('Seviye 1', style: text.headlineMedium),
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
                child: Center(
                  child: SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
                      itemCount: demoLevel1Topics.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 28),
                      itemBuilder: (context, i) => _TopicIsland(
                        topic: demoLevel1Topics[i],
                        color: AppColors.islands[i % AppColors.islands.length],
                      ),
                    ),
                  ),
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
  const _TopicIsland({required this.topic, required this.color});

  final TopicPreview topic;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: topic.locked ? 0.45 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BigButton(
            emoji: topic.locked ? '🔒' : topic.icon,
            size: 150,
            color: color,
            semanticLabel: topic.titleTr,
            onTap: topic.locked
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => TopicScreen(topic: topic)),
                    ),
          ),
          const SizedBox(height: 12),
          Text(topic.titleTr, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
