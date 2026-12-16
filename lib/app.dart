import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';

class KinderSpracheApp extends StatelessWidget {
  const KinderSpracheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KinderSprache',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}
