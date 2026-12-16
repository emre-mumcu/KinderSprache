import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Resimli kart: büyük emoji/görsel, isteğe bağlı altta küçük yazı.
/// [article] verilirse çerçeve artikel rengini alır (der/die/das).
class PictureCard extends StatelessWidget {
  const PictureCard({
    super.key,
    required this.emoji,
    this.caption,
    this.article,
    this.onTap,
    this.size = 180,
    this.highlight,
  });

  final String emoji;
  final String? caption;
  final String? article;
  final VoidCallback? onTap;
  final double size;

  /// Doğru/yanlış geri bildirimi için geçici çerçeve rengi.
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final border = highlight ?? AppColors.article(article) ?? Colors.transparent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSizes.radius),
          border: Border.all(color: border, width: 6),
          boxShadow: const [
            BoxShadow(color: Color(0x22000000), offset: Offset(0, 6), blurRadius: 12),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: FittedBox(child: Text(emoji)),
            ),
            if (caption != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  caption!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: size * 0.11),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
