import 'package:material_ui/material_ui.dart';

import '../../content/language_pairs.dart';
import '../../core/app_scope.dart';
import '../../core/storage/profiles.dart';
import '../../core/widgets/emoji.dart';

/// Ebeveyn alanında çocuk profillerini ekleme / düzenleme / silme.
class ProfilesSection extends StatelessWidget {
  const ProfilesSection({super.key});

  Future<void> _edit(BuildContext context, ProfileManager m, [Profile? p]) async {
    final name = TextEditingController(text: p?.name ?? '');
    var avatar = p?.avatar ?? ProfileManager.avatars[m.profiles.length % ProfileManager.avatars.length];
    var pair = p?.pair ?? LanguagePair.defaultId;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(p == null ? 'Yeni profil' : 'Profili düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Ad (isteğe bağlı, yalnızca bu cihazda)'),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in ProfileManager.avatars)
                    ChoiceChip(
                      label: Emoji(a, size: 32),
                      selected: a == avatar,
                      onSelected: (_) => setState(() => avatar = a),
                    ),
                ],
              ),
              if (LanguagePair.hasChoice) ...[
                const SizedBox(height: 16),
                const Align(alignment: Alignment.centerLeft, child: Text('Öğrenilen dil')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final lp in LanguagePair.all)
                      ChoiceChip(
                        avatar: Emoji(lp.flag, size: 22),
                        label: Text(lp.name),
                        selected: lp.id == pair,
                        onSelected: (_) => setState(() => pair = lp.id),
                      ),
                  ],
                ),
                const Text(
                  'Her dilin ilerlemesi ayrı saklanır; dil değiştirince eski ilerleme silinmez.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Kaydet')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (p == null) {
      await m.add(avatar: avatar, name: name.text, pair: pair);
    } else {
      await m.update(p.id, avatar: avatar, name: name.text, pair: pair);
    }
  }

  Future<void> _remove(BuildContext context, ProfileManager m, Profile p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profil silinsin mi?'),
        content: const Text('Bu profilin tüm ilerlemesi silinir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok ?? false) await m.remove(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final m = AppScope.of(context).profiles;
    return ListenableBuilder(
      listenable: m,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profiller', style: Theme.of(context).textTheme.titleLarge),
          const Text('Her çocuğun yıldızları, tekrarları ve ayarları ayrı tutulur.'),
          for (final p in m.profiles)
            ListTile(
              leading: Emoji(p.avatar, size: 36),
              title: Text(
                [
                  p.name.isEmpty ? '(adsız)' : p.name,
                  if (LanguagePair.hasChoice) LanguagePair.byId(p.pair).name,
                ].join(' · '),
              ),
              subtitle: p.id == m.activeProfile.id ? const Text('Şu an oynayan') : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Düzenle',
                    onPressed: () => _edit(context, m, p),
                  ),
                  if (m.profiles.length > 1)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Sil',
                      onPressed: () => _remove(context, m, p),
                    ),
                ],
              ),
            ),
          TextButton.icon(
            icon: const Icon(Icons.person_add),
            label: const Text('Profil ekle'),
            onPressed: () => _edit(context, m),
          ),
        ],
      ),
    );
  }
}
