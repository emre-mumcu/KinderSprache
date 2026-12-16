import 'package:material_ui/material_ui.dart';

import 'content/content_repository.dart';
import 'content/language_pairs.dart';
import 'core/app_scope.dart';
import 'core/audio/audio_service.dart';
import 'core/audio/voice_store.dart';
import 'core/speech/speech_service.dart';
import 'core/storage/custom_words.dart';
import 'core/storage/profiles.dart';
import 'core/storage/progress_store.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/profiles/profile_picker_screen.dart';

class KinderSpracheApp extends StatefulWidget {
  const KinderSpracheApp({super.key, required this.profiles, required this.voices, required this.words});

  final ProfileManager profiles;
  final VoiceStore voices;
  final CustomWordStore words;

  @override
  State<KinderSpracheApp> createState() => _KinderSpracheAppState();
}

class _KinderSpracheAppState extends State<KinderSpracheApp> {
  final _contents = <String, ContentRepository>{};
  late final _audio = TtsAudioService(voices: widget.voices);
  final _speech = SttSpeechService();
  late ProgressStore _progress;

  @override
  void initState() {
    super.initState();
    _bind(widget.profiles.progress);
    widget.profiles.addListener(_onProfilesChanged);
  }

  /// Etkin profilin ilerleme deposuna bağlan ve ayarlarını uygula.
  void _bind(ProgressStore p) {
    _progress = p..addListener(_applySettings);
    _applySettings();
  }

  void _onProfilesChanged() {
    final next = widget.profiles.progress;
    if (!identical(next, _progress)) {
      _progress.removeListener(_applySettings);
      _bind(next);
    }
    setState(() {});
  }

  /// Etkin profilin dil çiftinin içeriği (dil başına bir kez yüklenir).
  ContentRepository get _content {
    final pair = LanguagePair.byId(widget.profiles.activeProfile.pair);
    _audio.targetLang = pair.target;
    return _contents.putIfAbsent(pair.id, () => ContentRepository(pair: pair));
  }

  void _applySettings() {
    final s = _progress.settings;
    if (s.speechRate != _audio.speechRate) _audio.setRate(s.speechRate);
    _audio.effectsEnabled = s.sfxEnabled;
  }

  @override
  void dispose() {
    widget.profiles.removeListener(_onProfilesChanged);
    _progress.removeListener(_applySettings);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      content: _content,
      audio: _audio,
      progress: _progress,
      speech: _speech,
      profiles: widget.profiles,
      voices: widget.voices,
      words: widget.words,
      child: MaterialApp(
        title: 'KinderSprache',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        // Birden fazla çocuk varsa açılışta "Kim oynuyor?" ekranı.
        home: widget.profiles.profiles.length > 1 ? const ProfilePickerScreen() : const HomeScreen(),
      ),
    );
  }
}
