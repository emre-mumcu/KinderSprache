import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/emoji.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Cümle kur": cümle duyulur; karışık kelime kartlarına doğru sırayla dokunulur.
/// Yanlış kart sallanır; doğru kart cümle satırına geçer ve okunur.
class SentenceBuildActivity extends StatefulWidget {
  const SentenceBuildActivity({super.key, required this.lesson, required this.onDone});

  static const rounds = 4;

  final Lesson lesson;
  final ActivityDone onDone;

  static List<String> words(String s) =>
      s.replaceAll(RegExp(r'[.!?,„“"]'), '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  static bool _isSentence(ContentItem i) => i.article == null && words(i.target).length >= 3;

  /// En az 2 cümle (3+ kelime) gerekir.
  static bool canPlay(Lesson l) => l.items.where(_isSentence).length >= 2;

  @override
  State<SentenceBuildActivity> createState() => _SentenceBuildActivityState();
}

class _SentenceBuildActivityState extends State<SentenceBuildActivity> {
  final _rnd = math.Random();
  late final List<ContentItem> _queue =
      (widget.lesson.items.where(SentenceBuildActivity._isSentence).toList()..shuffle(_rnd))
          .take(SentenceBuildActivity.rounds)
          .toList();
  late AudioService _audio;
  bool _started = false;

  int _round = 0;
  int _correct = 0;
  late List<String> _words; // doğru sıra
  late List<int> _tiles; // karışık sıra (kelime indeksleri)
  int _placed = 0;
  bool _missed = false;
  final Map<int, int> _shakes = {};
  final Map<String, bool> _results = {};

  ContentItem get _item => _queue[_round];

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AppScope.of(context).audio;
    if (!_started) {
      _started = true;
      _intro();
    }
  }

  void _setupRound() {
    _words = SentenceBuildActivity.words(_item.target);
    _tiles = List.generate(_words.length, (i) => i)..shuffle(_rnd);
    _placed = 0;
    _missed = false;
    _shakes.clear();
  }

  Future<void> _intro() async {
    await _audio.speak('Dinle ve kelimeleri sırayla dokun.', lang: 'tr');
    if (mounted) await _speakSentence();
  }

  Future<void> _speakSentence() => _audio.speak(_item.target, lang: 'de');

  Future<void> _onTile(int wordIndex) async {
    if (_placed >= _words.length || wordIndex < _placed) return;
    // Aynı kelime cümlede iki kez geçebilir: metin eşitliği yeterli.
    if (_words[wordIndex] == _words[_placed]) {
      // Seçilen karoyu sıradaki konuma taşı (indeksleri takas et).
      final a = _tiles.indexOf(wordIndex), b = _tiles.indexOf(_placed);
      setState(() {
        _tiles[a] = _placed;
        _tiles[b] = wordIndex;
        _placed++;
      });
      if (_placed < _words.length) {
        _audio.speak(_words[_placed - 1], lang: 'de');
        return;
      }
      if (!_missed) _correct++;
      _results[_item.id] = !_missed;
      await _speakSentence();
      await _audio.effect(Sfx.correct);
      await _audio.speak(randomPraise(), lang: 'de');
      if (!mounted) return;
      if (_round + 1 >= _queue.length) {
        widget.onDone(ActivityResult(_correct, _queue.length, _results));
        return;
      }
      setState(() {
        _round++;
        _setupRound();
      });
      _speakSentence();
    } else {
      setState(() {
        _missed = true;
        _shakes[wordIndex] = (_shakes[wordIndex] ?? 0) + 1;
      });
      _audio.effect(Sfx.wrong, wait: false);
    }
  }

  Widget _tile(String word, {required Color color, VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minWidth: 72, minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 4))],
      ),
      child: Text(word, style: Theme.of(context).textTheme.titleLarge),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final remaining = [
      for (final i in _tiles)
        if (i >= _placed) i,
    ];
    return Column(
      children: [
        ItemDots(count: _queue.length, current: _round),
        const SizedBox(height: AppSizes.gap),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Emoji(_item.emoji, size: 100),
            const SizedBox(width: 24),
            BigButton(emoji: '🔊', color: AppColors.star, semanticLabel: 'Dinle', onTap: _speakSentence),
          ],
        ),
        const SizedBox(height: AppSizes.gap),
        // Cümle satırı: yerleşen kelimeler + boş yuvalar
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < _words.length; i++)
              i < _placed
                  ? _tile(_words[i], color: AppColors.islands[1])
                  : Container(
                      width: 72,
                      height: 64,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400, width: 3),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
          ],
        ),
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                for (final i in remaining)
                  Shake(
                    trigger: _shakes[i] ?? 0,
                    child: _tile(_words[i], color: Colors.white, onTap: () => _onTile(i)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
