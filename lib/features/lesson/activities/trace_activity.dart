import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../content/models.dart';
import '../../../core/app_scope.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_button.dart';
import '../activity.dart';
import 'flashcard_activity.dart' show ItemDots;

/// "Harfi çiz": soluk harfin üzerinden parmakla geçilir. Harf, küçük bir ızgaraya
/// çevrilir; parmağın harfin yeterince büyük kısmını kapladığı ve dışarıya çok
/// taşmadığı ölçülür. Puanlanmaz (yazma alıştırması).
class TraceActivity extends StatefulWidget {
  const TraceActivity({super.key, required this.lesson, required this.onDone});

  final Lesson lesson;
  final ActivityDone onDone;

  /// Izgara çözünürlüğü (harf bu kadar hücreye bölünür).
  static const grid = 48;

  /// Harfin en az bu oranı boyanınca tamam sayılır.
  static const needCoverage = 0.65;

  static bool canPlay(Lesson l) => l.letters.isNotEmpty;

  @override
  State<TraceActivity> createState() => _TraceActivityState();
}

class _TraceActivityState extends State<TraceActivity> {
  final _rnd = math.Random();

  /// Her harf için büyük ya da küçük hali (rastgele).
  late final List<({Letter letter, String glyph})> _tasks = [
    for (final l in widget.lesson.letters) (letter: l, glyph: _rnd.nextBool() ? l.upper : l.lower),
  ];
  late AudioService _audio;
  bool _started = false;

  int _index = 0;
  final List<List<Offset>> _strokes = [];
  final Set<int> _touched = {};
  List<bool>? _mask;
  List<bool>? _near;
  int _maskCount = 0;
  double _size = 0;
  bool _done = false;
  int _clears = 0;

  ({Letter letter, String glyph}) get _task => _tasks[_index];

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
    await _audio.speak('Parmağınla harfin üzerinden geç.', lang: 'tr');
    if (mounted) await _speak();
  }

  Future<void> _speak() => _audio.speakTarget(_task.letter.say);

  /// Harfi ızgara boyutunda bir resme çizip saydam olmayan hücreleri işaretler.
  Future<void> _buildMask(double size) async {
    const n = TraceActivity.grid;
    final glyph = _task.glyph;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec)..scale(n / size);
    paintGlyph(canvas, glyph, size, Colors.black);
    final img = await rec.endRecording().toImage(n, n);
    final data = await img.toByteData();
    img.dispose();
    if (data == null || !mounted || glyph != _task.glyph) return;
    final mask = List<bool>.generate(n * n, (i) => data.getUint8(i * 4 + 3) > 80);
    // Kenarda biraz pay: harfin hemen yanı "dışarı" sayılmaz.
    final near = List<bool>.generate(n * n, (i) {
      final x = i % n, y = i ~/ n;
      for (var dy = -2; dy <= 2; dy++) {
        for (var dx = -2; dx <= 2; dx++) {
          final xx = x + dx, yy = y + dy;
          if (xx >= 0 && yy >= 0 && xx < n && yy < n && mask[yy * n + xx]) return true;
        }
      }
      return false;
    });
    setState(() {
      _mask = mask;
      _near = near;
      _maskCount = mask.where((m) => m).length;
    });
  }

  void _addPoint(Offset p) {
    if (_done) return;
    const n = TraceActivity.grid;
    final cx = (p.dx / _size * n).floor(), cy = (p.dy / _size * n).floor();
    const r = 2; // fırça yarıçapı (hücre)
    for (var dy = -r; dy <= r; dy++) {
      for (var dx = -r; dx <= r; dx++) {
        final x = cx + dx, y = cy + dy;
        if (x >= 0 && y >= 0 && x < n && y < n && dx * dx + dy * dy <= r * r) _touched.add(y * n + x);
      }
    }
    setState(() => _strokes.last.add(p));
  }

  Future<void> _check() async {
    final mask = _mask, near = _near;
    if (_done || mask == null || near == null || _maskCount == 0) return;
    final inside = _touched.where((i) => mask[i]).length;
    final outside = _touched.where((i) => !near[i]).length;
    final coverage = inside / _maskCount;
    if (coverage >= TraceActivity.needCoverage && outside <= _touched.length * 0.35) {
      setState(() => _done = true);
      await _audio.effect(Sfx.correct);
      await _audio.speakTarget(_audio.phrases.randomPraise());
      await _speak();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) _next();
    } else if (outside > _maskCount) {
      // Bütün tahtayı karalamış: nazikçe sil ve tekrar denet.
      await _audio.effect(Sfx.wrong);
      _clear();
      await _audio.speakTarget(_audio.phrases.again);
    }
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _touched.clear();
      _clears++;
    });
  }

  void _next() {
    if (_index + 1 >= _tasks.length) {
      widget.onDone(const ActivityResult(0, 0));
      return;
    }
    setState(() {
      _index++;
      _strokes.clear();
      _touched.clear();
      _mask = null;
      _done = false;
      _clears = 0;
    });
    _buildMask(_size);
    _speak();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ItemDots(count: _tasks.length, current: _index),
        const SizedBox(height: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final size = math.min(c.maxWidth, c.maxHeight).clamp(120.0, 480.0);
              if (size != _size) {
                _size = size;
                _strokes.clear();
                _touched.clear();
                WidgetsBinding.instance.addPostFrameCallback((_) => _buildMask(size));
              }
              return Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    border: Border.all(color: _done ? AppColors.success : AppColors.secondary, width: 4),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    child: GestureDetector(
                      onPanStart: (d) {
                        _strokes.add([]);
                        _addPoint(d.localPosition);
                      },
                      onPanUpdate: (d) => _addPoint(d.localPosition),
                      onPanEnd: (_) => _check(),
                      child: CustomPaint(
                        size: Size.square(size),
                        painter: _TracePainter(glyph: _task.glyph, strokes: _strokes, done: _done),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            BigButton(emoji: '🧽', color: AppColors.secondary, semanticLabel: 'Sil', onTap: _clear),
            BigButton(emoji: '🔊', color: AppColors.star, semanticLabel: 'Tekrar dinle', onTap: _speak),
            // Takılırsa (birkaç silmeden sonra) atlanabilir.
            Opacity(
              opacity: _clears >= 3 ? 1 : 0.3,
              child: BigButton(
                emoji: '➡️',
                color: AppColors.success,
                semanticLabel: 'Sonraki',
                onTap: _clears >= 3 && !_done ? _next : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Harfi [size] karesinin ortasına çizer (hem ekranda hem ızgara için aynı yerleşim).
void paintGlyph(Canvas canvas, String glyph, double size, Color color) {
  final tp = TextPainter(
    text: TextSpan(
      text: glyph,
      style: TextStyle(
        fontFamily: 'Andika',
        fontSize: size * 0.72,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.0,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset((size - tp.width) / 2, (size - tp.height) / 2));
  tp.dispose();
}

class _TracePainter extends CustomPainter {
  _TracePainter({required this.glyph, required this.strokes, required this.done});

  final String glyph;
  final List<List<Offset>> strokes;
  final bool done;

  @override
  void paint(Canvas canvas, Size size) {
    paintGlyph(canvas, glyph, size.width, done ? AppColors.islands[1] : Colors.grey.shade300);
    final paint = Paint()
      ..color = done ? AppColors.success : AppColors.primary
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, paint.strokeWidth / 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final p in s.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  // Çizgiler yerinde değiştiği için her karede yeniden çizilir (küçük bir tuval).
  @override
  bool shouldRepaint(_TracePainter old) => true;
}
