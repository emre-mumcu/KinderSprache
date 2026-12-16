import 'package:material_ui/material_ui.dart';

import '../../core/widgets/emoji.dart';

import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import 'custom_words_screen.dart';
import 'profiles_section.dart';
import 'voice_record_screen.dart';

/// Ebeveyn alanı: ilerleme özeti ve ayarlar. (Yetişkinler için; metin tabanlı.)
class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key, required this.level});

  final LevelContent level;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final progress = scope.progress;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ebeveyn alanı'), backgroundColor: AppColors.background),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final s = progress.settings;
          final lessons = [for (final t in level.topics) ...t.lessons];
          final done = lessons.where((l) => progress.isCompleted(l.id)).length;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const ProfilesSection(),
              const Divider(height: 40),
              Text('Kişisel kelimeler', style: text.titleLarge),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Emoji('⭐', size: 36),
                title: Text('Çocuğunuzun hayatından kelimeler ekleyin (${scope.words.words.length} kelime)'),
                subtitle: const Text(
                  'Fotoğraf ya da emoji ile; ana ekranda ⭐ "Meine Wörter" olarak oynanır.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CustomWordsScreen())),
              ),
              const SizedBox(height: 16),
              Text('Kendi sesiniz', style: text.titleLarge),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Emoji('🎙️', size: 36),
                title: Text('Kelimeleri ve harfleri kendi sesinizle kaydedin (${scope.voices.count} kayıt)'),
                subtitle: const Text('Kayıtlı kelimeler cihazın sesi yerine sizin sesinizle çalınır.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => VoiceRecordScreen(level: level))),
              ),
              const Divider(height: 40),
              Text(
                'İlerleme · ${scope.profiles.activeProfile.avatar} ${scope.profiles.activeProfile.name} · Seviye ${level.level}',
                style: text.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Stat('⭐', '${progress.totalStars}', 'toplam yıldız'),
                  _Stat('📘', '$done / ${lessons.length}', 'ders tamamlandı'),
                  _Stat('👂', '${progress.seenCount}', 'kelime/kalıp görüldü'),
                  _Stat('🧠', '${progress.learnedCount}', 'iyi öğrenildi'),
                  _Stat('🔁', '${progress.dueItems().length}', 'bugün tekrar'),
                ],
              ),
              const SizedBox(height: 16),
              for (final t in level.topics)
                ListTile(
                  leading: Emoji(t.icon, size: 36),
                  title: Text('${t.titleSource} · ${t.titleTarget}'),
                  trailing: Text(
                    t.lessons
                        .map((l) => '★' * progress.starsFor(l.id) + '☆' * (3 - progress.starsFor(l.id)))
                        .join('  '),
                    style: const TextStyle(color: AppColors.primary, fontSize: 18),
                  ),
                ),
              const Divider(height: 40),
              Text('Ayarlar', style: text.titleLarge),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Konuşma hızı'),
                subtitle: Slider(
                  value: s.speechRate,
                  min: 0.25,
                  max: 0.65,
                  divisions: 8,
                  label: s.speechRate.toStringAsFixed(2),
                  onChanged: (v) => progress.updateSettings((x) => x.speechRate = v),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up),
                  tooltip: 'Sesi dene',
                  onPressed: () => scope.audio.speakTarget(scope.audio.phrases.sample),
                ),
              ),
              SwitchListTile(
                title: const Text('Söyle aktivitesi (mikrofon)'),
                subtitle: const Text(
                  'Konuşma tanıma işletim sisteminin servisini kullanır; çevrimdışı paket yoksa ses '
                  'sunucuda işlenebilir. Kapatınca bu adım derslerden çıkarılır.',
                ),
                value: s.speakEnabled,
                onChanged: (v) => progress.updateSettings((x) => x.speakEnabled = v),
              ),
              SwitchListTile(
                title: const Text('Ses efektleri'),
                subtitle: const Text('Doğru/yanlış cevaplarda kısa sesler.'),
                value: s.sfxEnabled,
                onChanged: (v) => progress.updateSettings((x) => x.sfxEnabled = v),
              ),
              SwitchListTile(
                title: const Text('Türkçe ipucu butonu (🇹🇷)'),
                subtitle: const Text('Kartlarda Türkçe anlamı dinleme butonu.'),
                value: s.turkishHints,
                onChanged: (v) => progress.updateSettings((x) => x.turkishHints = v),
              ),
              SwitchListTile(
                title: const Text('Tüm seviye, tema ve dersleri aç'),
                subtitle: const Text('Normalde bir sonraki bölüm, öncekini bitirince açılır.'),
                value: s.unlockAll,
                onChanged: (v) => progress.updateSettings((x) => x.unlockAll = v),
              ),
              const Divider(height: 40),
              Text('İpucu', style: text.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Ses gelmiyorsa veya kalitesizse: Ayarlar → Genel yönetim → Dil ve giriş → Metin okuma '
                '(TTS) bölümünden "Google Metin Okuma" motorunu seçin ve öğrenilen dilin (Almanca / İngilizce) ve Türkçenin ses verilerini indirin.\n\n'
                'Önerilen kullanım: günde 10–15 dakika, mümkünse birlikte. Yeni kelimeleri gün içinde '
                'öğrenilen dilde kullanmaya teşvik edin.',
              ),
              const SizedBox(height: 16),
              Text('Lisanslar', style: text.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Emoji çizimleri: OpenMoji – the open-source emoji and icon project (openmoji.org), '
                'lisans CC BY-SA 4.0.\n'
                'Yazı tipi: Andika, SIL International, SIL Open Font License 1.1.',
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => showLicensePage(context: context, applicationName: 'KinderSprache'),
                child: const Text('Tüm açık kaynak lisansları'),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('İlerlemeyi sıfırla'),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('İlerleme sıfırlansın mı?'),
                      content: const Text('Tüm yıldızlar ve tekrar bilgileri silinir. Ayarlar korunur.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sıfırla')),
                      ],
                    ),
                  );
                  if (ok ?? false) await progress.reset();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label);

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$icon  $value', style: Theme.of(context).textTheme.titleLarge),
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
