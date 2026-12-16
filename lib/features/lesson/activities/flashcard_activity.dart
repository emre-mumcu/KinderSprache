import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/picture_card.dart';
import '../activity.dart';

/// "Tanış" aktivitesi: kartlar tek tek gösterilir, hedef dilde sesli okunur.
/// Karta dokununca tekrar okunur; 🇹🇷 butonu Türkçe anlamı söyler.
/// Puanlanmaz (öğrenme adımı).
class FlashcardActivity extends StatefulWidget {
  const FlashcardActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<FlashcardActivity> createState() => _FlashcardActivityState();
}

class _FlashcardActivityState extends State<FlashcardActivity> {
  int _index = 0;
  bool _showSource = false;
  bool _started = false;
  late AudioService _audio;

  List<ContentItem> get _items => widget.lesson.items;
  ContentItem get _item => _items[_index];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    if (!_started) {
      _started = true;
      _intro();
    }
  }

  Future<void> _intro() async {
    await _audio.speak('Resme dokun ve dinle.', lang: 'tr');
    if (mounted) await _speakTarget();
  }

  Future<void> _speakTarget() => _audio.speak(_item.target, lang: 'de');

  Future<void> _speakSource() async {
    setState(() => _showSource = true);
    await _audio.speak(_item.source, lang: 'tr');
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0) return;
    if (next >= _items.length) {
      widget.onDone(const ActivityResult(0, 0));
      return;
    }
    setState(() {
      _index = next;
      _showSource = false;
    });
    _speakTarget();
  }

  @override
  Widget build(BuildContext context) {
    final cardSize = math.min(320.0, MediaQuery.sizeOf(context).shortestSide * 0.5);
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 64),
            const Spacer(),
            ItemDots(count: _items.length, current: _index),
            const Spacer(),
            // Ebeveyn ayarından kapatılabilir.
            Visibility(
              visible: AppScope.of(context).progress.settings.turkishHints,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: BigButton(
                emoji: '🇹🇷',
                size: 64,
                color: AppColors.islands[4],
                semanticLabel: 'Türkçesi',
                onTap: _speakSource,
              ),
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                  child: PictureCard(
                    key: ValueKey(_item.id),
                    emoji: _item.emoji,
                    caption: _item.target,
                    article: _item.article,
                    size: cardSize,
                    onTap: _speakTarget,
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedOpacity(
                  opacity: _showSource ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _item.source,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Opacity(
              opacity: _index == 0 ? 0.3 : 1,
              child: BigButton(
                emoji: '⬅️',
                color: AppColors.secondary,
                semanticLabel: 'Önceki',
                onTap: _index == 0 ? null : () => _go(-1),
              ),
            ),
            BigButton(emoji: '🔊', color: AppColors.star, semanticLabel: 'Tekrar dinle', onTap: _speakTarget),
            BigButton(
              emoji: _index == _items.length - 1 ? '🏁' : '➡️',
              color: AppColors.success,
              semanticLabel: 'Sonraki',
              onTap: () => _go(1),
            ),
          ],
        ),
      ],
    );
  }
}

/// Aktivite içindeki tur/kart ilerleme noktaları.
class ItemDots extends StatelessWidget {
  const ItemDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 22 : 14,
            height: 14,
            decoration: BoxDecoration(
              color: i <= current ? AppColors.primary : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
      ],
    );
  }
}
