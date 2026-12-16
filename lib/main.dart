import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/audio/voice_store.dart';
import 'core/storage/custom_words.dart';
import 'core/storage/profiles.dart';
import 'core/widgets/emoji.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EmojiAssets.load();
  final profiles = await ProfileManager.load();
  final voices = await VoiceStore.load();
  final words = await CustomWordStore.load();
  runApp(KinderSpracheApp(profiles: profiles, voices: voices, words: words));
}
