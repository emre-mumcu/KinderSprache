import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';

/// Ders sonu ödül ekranı: yıldızlar tek tek belirir, maskot övgü söyler.
class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key, required this.stars, required this.onReplay});

  final int stars;
  final void Function(BuildContext context) onReplay;

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();
  bool _spoken = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spoken) {
      _spoken = true;
      _celebrate();
    }
  }

  Future<void> _celebrate() async {
    final audio = AppScope.of(context).audio;
    await audio.speak('Super gemacht!', lang: 'de');
    if (mounted) {
      await audio.speak('${widget.stars} yıldız kazandın!', lang: 'tr');
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _c,
                        curve: Interval(i * 0.25, i * 0.25 + 0.5, curve: Curves.elasticOut),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Opacity(
                          opacity: i < widget.stars ? 1 : 0.18,
                          child: Text('⭐', style: TextStyle(fontSize: i == 1 ? 110 : 84)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Mascot(message: 'Super gemacht!'),
              const SizedBox(height: 32),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BigButton(
                    emoji: '🔁',
                    color: AppColors.secondary,
                    semanticLabel: 'Tekrar oyna',
                    onTap: () => widget.onReplay(context),
                  ),
                  const SizedBox(width: 40),
                  BigButton(
                    emoji: '✔️',
                    size: 110,
                    color: AppColors.success,
                    semanticLabel: 'Devam',
                    onTap: () => Navigator.of(context).pop(),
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
