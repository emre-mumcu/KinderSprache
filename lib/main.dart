import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/storage/profiles.dart';
import 'core/widgets/emoji.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EmojiAssets.load();
  final profiles = await ProfileManager.load();
  runApp(KinderSpracheApp(profiles: profiles));
}
