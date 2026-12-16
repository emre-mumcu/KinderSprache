import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Ebeveyn kapısı: küçük çocukların çözemeyeceği bir çarpma sorusu.
/// Doğru cevapta true döner.
Future<bool> showParentGate(BuildContext context) async {
  final rnd = math.Random();
  final a = 3 + rnd.nextInt(7);
  final b = 3 + rnd.nextInt(7);
  final answer = a * b;
  final options = <int>{answer};
  while (options.length < 4) {
    final o = answer + (rnd.nextInt(13) - 6);
    if (o > 0) options.add(o);
  }
  final shuffled = options.toList()..shuffle(rnd);

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Ebeveyn alanı'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$a × $b = ?', style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final o in shuffled)
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(72, 56),
                    backgroundColor: AppColors.secondary,
                  ),
                  onPressed: () => Navigator.of(ctx).pop(o == answer),
                  child: Text('$o', style: const TextStyle(fontSize: 22)),
                ),
            ],
          ),
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Vazgeç'))],
    ),
  );
  return ok ?? false;
}
