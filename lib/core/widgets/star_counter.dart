import 'package:material_ui/material_ui.dart';

import 'emoji.dart';

import '../theme/app_theme.dart';

class StarCounter extends StatelessWidget {
  const StarCounter({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.star, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Emoji('⭐', size: 28),
          const SizedBox(width: 6),
          Text('$stars', style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
