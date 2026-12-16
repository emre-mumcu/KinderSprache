import 'package:material_ui/material_ui.dart';

import '../../core/widgets/emoji.dart';

import '../../core/app_scope.dart';
import '../../core/audio/audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';

/// Ders sonu ödül ekranı: yıldızlar tek tek belirir, maskot övgü söyler.
class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key, required this.stars, required this.onReplay, this.sticker});

  final int stars;

  /// Tema bittiyse kazanılan yeni çıkartma (tema ikonu).
  final String? sticker;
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
    await audio.effect(Sfx.success);
    await audio.speak('Super gemacht!', lang: 'de');
    if (mounted) {
      await audio.speak('${widget.stars} yıldız kazandın!', lang: 'tr');
    }
    if (mounted && widget.sticker != null) {
      await audio.speak('Yeni bir çıkartma kazandın!', lang: 'tr');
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
              const Emoji('🎉', size: 96),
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
                          child: Emoji('⭐', size: i == 1 ? 120 : 92),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (widget.sticker != null) _NewSticker(emoji: widget.sticker!),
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

/// "Yeni çıkartma!" rozeti: dönerek büyüyen tema ikonu.
class _NewSticker extends StatelessWidget {
  const _NewSticker({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (_, v, child) => Transform.rotate(
        angle: (1 - v) * 3,
        child: Transform.scale(scale: v, child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.star,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 6),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6))],
        ),
        child: Emoji(emoji, size: 64),
      ),
    );
  }
}
