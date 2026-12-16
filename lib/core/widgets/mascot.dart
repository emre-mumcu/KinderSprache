import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Maskot "Fini" (tilki) ve konuşma balonu. Hafifçe zıplar.
class Mascot extends StatefulWidget {
  const Mascot({super.key, this.message, this.size = 72});

  final String? message;
  final double size;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)),
            child: child,
          ),
          child: Text('🦊', style: TextStyle(fontSize: widget.size)),
        ),
        if (widget.message != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.radius),
                border: Border.all(color: AppColors.primary, width: 3),
              ),
              child: Text(widget.message!, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
        ],
      ],
    );
  }
}
