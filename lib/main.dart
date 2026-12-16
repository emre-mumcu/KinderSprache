import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/storage/progress_store.dart';
import 'core/widgets/emoji.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EmojiAssets.load();
  final progress = await ProgressStore.load();
  runApp(KinderSpracheApp(progress: progress));
}
