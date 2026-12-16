import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/audio/voice_store.dart';
import '../../core/widgets/emoji.dart';

/// Ebeveyn alanı: kelimeleri ve harfleri kendi sesinizle kaydetme.
/// Kayıtlı metinler oyunlarda TTS yerine sizin sesinizle çalınır.
class VoiceRecordScreen extends StatefulWidget {
  const VoiceRecordScreen({super.key, required this.level});

  /// Ebeveyn alanının açıldığı seviye.
  final LevelContent level;

  @override
  State<VoiceRecordScreen> createState() => _VoiceRecordScreenState();
}

typedef _Entry = ({String emoji, String text});

class _VoiceRecordScreenState extends State<VoiceRecordScreen> {
  LevelContent? _letters;

  /// Şu an kaydedilen metin ve başlangıç zamanı.
  String? _recording;
  DateTime? _startedAt;
  late VoiceStore _voices;
  late String _lang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _voices = AppScope.of(context).voices;
    _lang = AppScope.of(context).audio.targetLang;
    if (_letters == null) {
      AppScope.of(context).content.loadLetters().then((l) {
        if (mounted) setState(() => _letters = l);
      });
    }
  }

  @override
  void deactivate() {
    // Ekrandan çıkılırken süren kaydı sakla (setState olmadan).
    final text = _recording;
    if (text != null) {
      _recording = null;
      _voices.stopRecording(_lang, text, length: DateTime.now().difference(_startedAt ?? DateTime.now()));
    }
    super.deactivate();
  }

  List<({String title, String icon, List<_Entry> entries})> get _groups {
    final groups = <({String title, String icon, List<_Entry> entries})>[];
    final letters = _letters;
    if (letters != null) {
      for (final l in letters.topics.first.lessons) {
        groups.add((
          title: 'Harfler: ${l.letters.map((x) => x.upper).join(', ')}',
          icon: '🔤',
          entries: [
            for (final x in l.letters) (emoji: '🔤', text: x.say),
            for (final w in l.items) (emoji: w.emoji, text: w.target),
          ],
        ));
      }
    }
    final words = AppScope.of(context).words.words;
    if (words.isNotEmpty) {
      final store = AppScope.of(context).words;
      groups.add((
        title: 'Benim kelimelerim',
        icon: '⭐',
        entries: [for (final w in words) (emoji: store.itemFor(w).emoji, text: w.target)],
      ));
    }
    for (final t in widget.level.topics) {
      final seen = <String>{};
      groups.add((
        title: '${t.titleSource} (${t.titleTarget})',
        icon: t.icon,
        entries: [
          (emoji: t.icon, text: t.titleTarget),
          for (final l in t.lessons)
            for (final i in l.items)
              if (seen.add(i.target)) (emoji: i.emoji, text: i.target),
        ],
      ));
    }
    return groups;
  }

  Future<void> _start(String text) async {
    if (_recording != null) await _stop(_recording!);
    final ok = await _voices.startRecording(_lang, text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Kayıt başlatılamadı. Mikrofon iznini kontrol edin.')));
      return;
    }
    setState(() {
      _recording = text;
      _startedAt = DateTime.now();
    });
  }

  Future<void> _stop(String text) async {
    final length = DateTime.now().difference(_startedAt ?? DateTime.now());
    setState(() => _recording = null);
    await _voices.stopRecording(_lang, text, length: length);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final voices = scope.voices;
    final lang = scope.audio.targetLang;
    return Scaffold(
      appBar: AppBar(title: const Text('Kendi sesiniz')),
      body: !voices.supported
          ? const Center(child: Text('Bu cihazda ses kaydı desteklenmiyor.'))
          : ListenableBuilder(
              listenable: voices,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Bir kelimenin yanındaki 🎙️ düğmesine dokunun, kelimeyi söyleyin ve ⏹️ ile bitirin. '
                    'Kayıtlı kelimeler oyunlarda cihazın sesi yerine sizin sesinizle çalınır.\n\n'
                    'Harflerde örneğin "M wie Maus" yerine harfin sesini ("mmm… Maus") kaydedebilirsiniz; '
                    'okulda harfler sesleriyle öğretilir.\n\n'
                    'Kayıtlar yalnızca bu cihazda saklanır ve tüm profiller için ortaktır.',
                  ),
                  const SizedBox(height: 8),
                  Text('Kayıtlı: ${voices.count}', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final g in _groups)
                    Card(
                      child: ExpansionTile(
                        leading: Emoji(g.icon, size: 32),
                        title: Text(g.title),
                        subtitle: Text(
                          '${g.entries.where((e) => voices.has(lang, e.text)).length} / ${g.entries.length} kayıtlı',
                        ),
                        children: [
                          for (final e in g.entries)
                            _EntryTile(
                              entry: e,
                              recorded: voices.has(lang, e.text),
                              recording: _recording == e.text,
                              onRecord: () => _recording == e.text ? _stop(e.text) : _start(e.text),
                              onPlay: () => scope.audio.speak(e.text, lang: lang),
                              onDelete: () => voices.delete(lang, e.text),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.recorded,
    required this.recording,
    required this.onRecord,
    required this.onPlay,
    required this.onDelete,
  });

  final _Entry entry;
  final bool recorded;
  final bool recording;
  final VoidCallback onRecord;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Emoji(entry.emoji, size: 32),
      title: Text(entry.text),
      subtitle: Text(recorded ? '✓ Sizin sesiniz' : 'Cihaz sesi'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(recording ? Icons.stop_circle : Icons.mic, color: recording ? Colors.red : null),
            tooltip: recording ? 'Kaydı bitir' : 'Kaydet',
            iconSize: 32,
            onPressed: onRecord,
          ),
          IconButton(icon: const Icon(Icons.play_arrow), tooltip: 'Dinle', onPressed: onPlay),
          if (recorded)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Kaydı sil', onPressed: onDelete),
        ],
      ),
    );
  }
}
