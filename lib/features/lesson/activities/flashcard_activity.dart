import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/mascot.dart';
import '../../../core/widgets/picture_card.dart';

/// "Tanış" aktivitesi: kartlar tek tek gösterilir, hedef dilde sesli okunur.
/// Karta dokununca tekrar okunur; 🇹🇷 butonu Türkçe anlamı söyler.
class FlashcardActivity extends StatefulWidget {
  const FlashcardActivity({super.key, required this.lesson, this.onFinished});

  final Lesson lesson;

  /// Faz 3'te ders oynatıcı sonraki aktiviteye geçmek için kullanacak.
  final VoidCallback? onFinished;

  @override
  State<FlashcardActivity> createState() => _FlashcardActivityState();
}

class _FlashcardActivityState extends State<FlashcardActivity> {
  int _index = 0;
  bool _showSource = false;
  bool _done = false;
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

  Future<void> _speakTarget() =>
      _audio.speak(_item.target, lang: 'de');

  Future<void> _speakSource() async {
    setState(() => _showSource = true);
    await _audio.speak(_item.source, lang: 'tr');
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0) return;
    if (next >= _items.length) {
      setState(() => _done = true);
      _audio.speak('Super gemacht!', lang: 'de');
      return;
    }
    setState(() {
      _index = next;
      _showSource = false;
    });
    _speakTarget();
  }

  @override
  void dispose() {
    _audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final cardSize = math.min(320.0, shortest * 0.55);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gap),
          child: Column(
            children: [
              Row(
                children: [
                  BigButton(
                    emoji: '✖️',
                    size: 64,
                    color: Colors.grey.shade300,
                    semanticLabel: 'Kapat',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  _ProgressDots(count: _items.length, current: _done ? _items.length : _index),
                  const Spacer(),
                  BigButton(
                    emoji: '🇹🇷',
                    size: 64,
                    color: AppColors.islands[4],
                    semanticLabel: 'Türkçesi',
                    onTap: _done ? null : _speakSource,
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: _done
                      ? _FinishView(onClose: () {
                          widget.onFinished?.call();
                          if (widget.onFinished == null) Navigator.of(context).pop();
                        })
                      : Column(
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
                              child: Text(_item.source,
                                  style: text.titleLarge?.copyWith(color: Colors.grey.shade600)),
                            ),
                          ],
                        ),
                ),
              ),
              if (!_done)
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
                    BigButton(
                      emoji: '🔊',
                      color: AppColors.star,
                      semanticLabel: 'Tekrar dinle',
                      onTap: _speakTarget,
                    ),
                    BigButton(
                      emoji: _index == _items.length - 1 ? '🏁' : '➡️',
                      color: AppColors.success,
                      semanticLabel: 'Sonraki',
                      onTap: () => _go(1),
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

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.count, required this.current});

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

class _FinishView extends StatelessWidget {
  const _FinishView({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🎉', style: TextStyle(fontSize: 96)),
        const SizedBox(height: 12),
        const Mascot(message: 'Super gemacht!'),
        const SizedBox(height: 24),
        BigButton(emoji: '✔️', color: AppColors.success, semanticLabel: 'Bitti', onTap: onClose),
      ],
    );
  }
}
