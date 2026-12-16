import 'package:material_ui/material_ui.dart';

import '../../core/widgets/emoji.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';

/// Çıkartma albümü: tamamlanan her tema bir çıkartma verir.
/// Kazanılan çıkartmaya dokununca temanın Almanca adı okunur.
class AlbumScreen extends StatelessWidget {
  const AlbumScreen({super.key, required this.topics});

  final List<Topic> topics;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final progress = scope.progress;
    final earned = topics.where((t) => t.lessons.every((l) => progress.isCompleted(l.id))).toSet();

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
                  Text(
                    '📒  ${earned.length} / ${topics.length}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
              Expanded(
                child: GridView.extent(
                  maxCrossAxisExtent: 150,
                  padding: const EdgeInsets.all(AppSizes.gap),
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  children: [
                    for (final (i, t) in topics.indexed)
                      GestureDetector(
                        onTap: earned.contains(t) ? () => scope.audio.speak(t.titleTarget, lang: 'de') : null,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: earned.contains(t)
                                ? AppColors.islands[i % AppColors.islands.length]
                                : Colors.grey.shade200,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: earned.contains(t) ? AppColors.star : Colors.grey.shade300,
                              width: 5,
                            ),
                          ),
                          child: Opacity(
                            opacity: earned.contains(t) ? 1 : 0.15,
                            child: Emoji(t.icon, size: 72),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Mascot(message: earned.isEmpty ? 'Bir temayı bitir, çıkartma kazan!' : 'Toll! Weiter so!'),
            ],
          ),
        ),
      ),
    );
  }
}
