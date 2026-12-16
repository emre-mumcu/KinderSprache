import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/picture_card.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Artikel": isim, der (mavi) / die (kırmızı) / das (yeşil) kutularından
/// doğru olana sürüklenir ya da kutuya dokunulur.
class ArticleSortActivity extends StatefulWidget {
  const ArticleSortActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  /// Bu aktivite için en az 3 artikelli isim gerekir.
  static bool canPlay(Lesson l) => l.items.where((i) => i.article != null).length >= 3;

  @override
  State<ArticleSortActivity> createState() => _ArticleSortActivityState();
}

class _ArticleSortActivityState extends State<ArticleSortActivity> {
  late final List<ContentItem> _queue = widget.lesson.items.where((i) => i.article != null).toList()
    ..shuffle(math.Random());
  late AudioService _audio;
  bool _started = false;
  int _round = 0;
  int _correct = 0;
  int _shake = 0;
  bool _missed = false;
  bool _busy = false;
  bool _solved = false;
  final Map<String, bool> _results = {};

  ContentItem get _item => _queue[_round];

  /// "der Stift" → "Stift"
  String get _noun => _item.target.replaceFirst(RegExp(r'^(der|die|das)\s+'), '');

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
    await _audio.speak('Kelimeyi doğru renkli kutuya koy: der, die ya da das.', lang: 'tr');
    if (mounted) await _speakNoun();
  }

  Future<void> _speakNoun() => _audio.speakTarget(_noun);

  Future<void> _answer(String article) async {
    if (_busy || _solved) return;
    _busy = true;
    if (article == _item.article) {
      setState(() => _solved = true);
      if (!_missed) _correct++;
      _results[_item.id] = !_missed;
      await _audio.speakTarget(_item.target);
      await _audio.effect(Sfx.correct);
      await _audio.speakTarget(_audio.phrases.randomPraise());
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      if (_round + 1 >= _queue.length) {
        widget.onDone(ActivityResult(_correct, _queue.length, _results));
        return;
      }
      setState(() {
        _round++;
        _missed = false;
        _solved = false;
      });
      _busy = false;
      _speakNoun();
    } else {
      setState(() {
        _missed = true;
        _shake++;
      });
      await _audio.effect(Sfx.wrong);
      await _audio.speakTarget(_audio.phrases.again);
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardSize = math.min(220.0, MediaQuery.sizeOf(context).height * 0.34);
    final card = PictureCard(
      key: ValueKey(_item.id),
      emoji: _item.emoji,
      caption: _solved ? _item.target : _noun,
      article: _solved ? _item.article : null,
      size: cardSize,
      onTap: _speakNoun,
    );
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        Expanded(
          child: Center(
            child: Shake(
              trigger: _shake,
              child: Draggable<String>(
                data: _item.id,
                maxSimultaneousDrags: _solved ? 0 : 1,
                feedback: Material(
                  color: Colors.transparent,
                  child: Opacity(opacity: 0.85, child: card),
                ),
                childWhenDragging: Opacity(opacity: 0.3, child: card),
                child: card,
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final a in const ['der', 'die', 'das'])
              DragTarget<String>(
                onAcceptWithDetails: (_) => _answer(a),
                builder: (context, candidates, _) => GestureDetector(
                  onTap: () => _answer(a),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 150,
                    height: candidates.isNotEmpty ? 120 : 104,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.article(a),
                      borderRadius: BorderRadius.circular(AppSizes.radius),
                      border: Border.all(color: Colors.white, width: candidates.isNotEmpty ? 6 : 0),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), offset: Offset(0, 6))],
                    ),
                    child: Text(
                      a,
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
