import 'package:material_ui/material_ui.dart';

import 'content/content_repository.dart';
import 'core/app_scope.dart';
import 'core/audio/audio_service.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';

class KinderSpracheApp extends StatelessWidget {
  KinderSpracheApp({super.key});

  final _content = ContentRepository();
  final _audio = TtsAudioService();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      content: _content,
      audio: _audio,
      child: MaterialApp(
        title: 'KinderSprache',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
