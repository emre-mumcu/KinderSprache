import 'package:material_ui/material_ui.dart';

import 'content/content_repository.dart';
import 'core/app_scope.dart';
import 'core/audio/audio_service.dart';
import 'core/speech/speech_service.dart';
import 'core/storage/progress_store.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';

class KinderSpracheApp extends StatelessWidget {
  KinderSpracheApp({super.key, required this.progress});

  final ProgressStore progress;
  final _content = ContentRepository();
  final _audio = TtsAudioService();
  final _speech = SttSpeechService();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      content: _content,
      audio: _audio,
      progress: progress,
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
