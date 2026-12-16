import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/storage/progress_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progress = await ProgressStore.load();
  runApp(KinderSpracheApp(progress: progress));
}
