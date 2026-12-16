import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';
import '../home/home_screen.dart';

/// "Kim oynuyor?": çocuk kendi hayvan avatarına dokunur.
class ProfilePickerScreen extends StatefulWidget {
  const ProfilePickerScreen({super.key});

  @override
  State<ProfilePickerScreen> createState() => _ProfilePickerScreenState();
}

class _ProfilePickerScreenState extends State<ProfilePickerScreen> {
  bool _spoken = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spoken) {
      _spoken = true;
      AppScope.of(context).audio.speak('Kim oynuyor?', lang: 'tr');
    }
  }

  Future<void> _pick(String id) async {
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    await scope.profiles.select(id);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeScreen(key: ValueKey(id))),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profiles = AppScope.of(context).profiles.profiles;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Mascot(message: 'Wer spielt? · Kim oynuyor?'),
            Expanded(
              child: Center(
                child: Wrap(
                  spacing: 40,
                  runSpacing: 32,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final (i, p) in profiles.indexed)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BigButton(
                            emoji: p.avatar,
                            size: 150,
                            color: AppColors.islands[i % AppColors.islands.length],
                            semanticLabel: p.name.isEmpty ? 'Profil ${i + 1}' : p.name,
                            onTap: () => _pick(p.id),
                          ),
                          const SizedBox(height: 12),
                          Text(p.name, style: Theme.of(context).textTheme.titleLarge),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
