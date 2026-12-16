import 'package:material_ui/material_ui.dart';

import 'emoji.dart';

import '../theme/app_theme.dart';

/// Büyük, yuvarlak, ikon (emoji) tabanlı buton. Basınca hafifçe küçülür.
class BigButton extends StatefulWidget {
  const BigButton({
    super.key,
    required this.emoji,
    required this.onTap,
    this.color = AppColors.primary,
    this.size = 88,
    this.semanticLabel,
  });

  final String emoji;
  final VoidCallback? onTap;
  final Color color;
  final double size;
  final String? semanticLabel;

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final size = widget.size < AppSizes.minTouch ? AppSizes.minTouch : widget.size;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.9 : 1,
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.4),
                  offset: const Offset(0, 6),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Emoji(widget.emoji, size: size * 0.55),
          ),
        ),
      ),
    );
  }
}
