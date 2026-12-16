import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/emoji.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Hikâye": kısa hikâye cümle cümle okunur. Okunan cümleler ekranda kalır
/// (okuma desteği); son cümle vurgulanır. Puanlanmaz — anlama soruları
/// ardından gelen Sahne aktivitesindedir.
class StoryActivity extends StatefulWidget {
  const StoryActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  @override
  State<StoryActivity> createState() => _StoryActivityState();
}

class _StoryActivityState extends State<StoryActivity> {
  int _index = 0;
  bool _showSource = false;
  bool _started = false;
  late AudioService _audio;
  final _scroll = ScrollController();

  List<StoryLine> get _lines => widget.lesson.story;
  StoryLine get _line => _lines[_index];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    if (!_started) {
      _started = true;
      _intro();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _intro() async {
    await _audio.speak('Hikâyeyi dinle ve oku.', lang: 'tr');
    if (mounted) await _speakLine();
  }

  Future<void> _speakLine() => _audio.speak(_line.target, lang: 'de');

  void _next() {
    if (_index + 1 >= _lines.length) {
      widget.onDone(const ActivityResult(0, 0));
      return;
    }
    setState(() {
      _index++;
      _showSource = false;
    });
    _speakLine();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hints = AppScope.of(context).progress.settings.turkishHints;
    final emojiSize = math.min(180.0, MediaQuery.sizeOf(context).height * 0.3);
    return Column(
      children: [
        ItemDots(count: _lines.length, current: _index),
        const SizedBox(height: AppSizes.gap),
        Expanded(
          child: Row(
            children: [
              // Sol: şu anki cümlenin resmi
              SizedBox(
                width: emojiSize + 40,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: GestureDetector(
                      key: ValueKey(_index),
                      onTap: _speakLine,
                      child: Emoji(_line.emoji, size: emojiSize),
                    ),
                  ),
                ),
              ),
              // Sağ: hikâye metni (okunanlar soluk, şu anki vurgulu)
              Expanded(
                child: ListView(
                  controller: _scroll,
                  children: [
                    for (var i = 0; i <= _index; i++)
                      GestureDetector(
                        onTap: () => _audio.speak(_lines[i].target, lang: 'de'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: i == _index ? AppColors.card : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: i == _index ? AppColors.secondary : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _lines[i].target,
                                style: text.titleLarge?.copyWith(
                                  color: i == _index ? AppColors.text : Colors.grey.shade600,
                                ),
                              ),
                              if (i == _index && _showSource)
                                Text(
                                  _lines[i].source,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Opacity(
              opacity: hints ? 1 : 0,
              child: BigButton(
                emoji: '🇹🇷',
                size: 72,
                color: AppColors.islands[4],
                semanticLabel: 'Türkçesi',
                onTap: hints
                    ? () {
                        setState(() => _showSource = true);
                        _audio.speak(_line.source, lang: 'tr');
                      }
                    : null,
              ),
            ),
            BigButton(emoji: '🔊', color: AppColors.star, semanticLabel: 'Tekrar dinle', onTap: _speakLine),
            BigButton(
              emoji: _index == _lines.length - 1 ? '🏁' : '➡️',
              color: AppColors.success,
              semanticLabel: 'Sonraki',
              onTap: _next,
            ),
          ],
        ),
      ],
    );
  }
}
