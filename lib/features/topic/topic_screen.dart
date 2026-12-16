import 'package:material_ui/material_ui.dart';

import '../../content/demo_topics.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';

/// Tema ekranı: dersler büyük numaralı butonlar olarak listelenir.
/// Faz 3'te ders oynatıcıya bağlanacak.
class TopicScreen extends StatelessWidget {
  const TopicScreen({super.key, required this.topic});

  final TopicPreview topic;

  @override
  Widget build(BuildContext context) {
    const lessons = ['1️⃣', '2️⃣', '3️⃣'];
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
                  Text('${topic.icon}  ${topic.titleDe}',
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
              Expanded(
                child: Center(
                  child: Wrap(
                    spacing: 40,
                    runSpacing: 24,
                    children: [
                      for (final l in lessons)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BigButton(emoji: l, size: 130, onTap: () {}),
                            const SizedBox(height: 8),
                            const Text('☆☆☆', style: TextStyle(fontSize: 28, color: AppColors.star)),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Mascot(message: 'Los geht\'s!'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
