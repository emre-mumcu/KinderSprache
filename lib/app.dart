import 'package:material_ui/material_ui.dart';

import 'content/content_repository.dart';
import 'core/app_scope.dart';
import 'core/audio/audio_service.dart';
import 'core/speech/speech_service.dart';
import 'core/storage/progress_store.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';

class KinderSpracheApp extends StatefulWidget {
  const KinderSpracheApp({super.key, required this.progress});

  final ProgressStore progress;

  @override
  State<KinderSpracheApp> createState() => _KinderSpracheAppState();
}

class _KinderSpracheAppState extends State<KinderSpracheApp> {
  final _content = ContentRepository();
  late final _audio = TtsAudioService(speechRate: widget.progress.settings.speechRate)
    ..effectsEnabled = widget.progress.settings.sfxEnabled;
  final _speech = SttSpeechService();

  @override
  void initState() {
    super.initState();
    widget.progress.addListener(_applySettings);
  }

  void _applySettings() {
    final rate = widget.progress.settings.speechRate;
    if (rate != _audio.speechRate) _audio.setRate(rate);
    _audio.effectsEnabled = widget.progress.settings.sfxEnabled;
  }

  @override
  void dispose() {
    widget.progress.removeListener(_applySettings);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      content: _content,
      audio: _audio,
      progress: widget.progress,
      speech: _speech,
      child: MaterialApp(
        title: 'KinderSprache',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
