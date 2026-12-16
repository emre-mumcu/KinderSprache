import 'package:material_ui/material_ui.dart';

import '../../core/widgets/emoji.dart';

import '../../content/language_pairs.dart';
import '../../content/models.dart';
import '../../core/app_scope.dart';
import '../../core/storage/progress_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/big_button.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/star_counter.dart';
import '../lesson/lesson_player.dart';
import '../parent/parent_gate.dart';
import '../parent/parent_screen.dart';
import '../profiles/profile_picker_screen.dart';
import '../rewards/album_screen.dart';
import '../topic/topic_screen.dart';

/// Seviye haritası: temalar yatay kaydırılan "adalar" olarak gösterilir.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

typedef _LevelView = ({LevelContent content, bool locked});

class _HomeScreenState extends State<HomeScreen> {
  int _level = 1;
  Future<_LevelView>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load(_level);
  }

  /// Seviye, bir öncekinin tüm dersleri bitince açılır (veya ebeveyn hepsini açtıysa).
  Future<_LevelView> _load(int level) async {
    final scope = AppScope.of(context);
    final content = await scope.content.loadLevel(level);
    var locked = false;
    if (level > 1 && !scope.progress.settings.unlockAll) {
      final prev = await scope.content.loadLevel(level - 1);
      locked = !prev.topics.every((t) => t.lessons.every((l) => scope.progress.isCompleted(l.id)));
    }
    return (content: content, locked: locked);
  }

  void _switchLevel(int delta) {
    final levels = AppScope.of(context).content.availableLevels;
    final i = levels.indexOf(_level) + delta;
    if (i < 0 || i >= levels.length) return;
    setState(() {
      _level = levels[i];
      _future = _load(_level);
    });
  }

  List<String> _dueIn(LevelContent level, ProgressStore progress) =>
      progress.dueItems().where(level.items.containsKey).toList();

  Future<void> _startReview(LevelContent level) async {
    final scope = AppScope.of(context);
    final ids = _dueIn(level, scope.progress);
    if (ids.length < 4) {
      // Tekrar günü gelmemiş olsa da en zayıf öğelerle tamamla.
      for (final id in scope.progress.seenItemsByWeakness()) {
        if (ids.length >= 6) break;
        if (level.items.containsKey(id) && !ids.contains(id)) ids.add(id);
      }
    }
    if (ids.length < 4) {
      await scope.audio.speak('Önce birkaç ders oynayalım!', lang: 'tr');
      return;
    }
    final items = [for (final id in ids.take(6)) level.items[id]!];
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonPlayer(
          lesson: Lesson(
            id: 'review_${level.level}',
            items: items,
            activities: const ['listen_choose', 'true_false'],
          ),
          pool: level.items.values.toList(),
          isReview: true,
        ),
      ),
    );
  }

  /// Ebeveynin eklediği kişisel kelimeler ("Meine Wörter").
  void _openMyWords(Topic topic) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TopicScreen(topic: topic, pool: [for (final l in topic.lessons) ...l.items]),
      ),
    );
  }

  /// Harfler bölümü: seviyelerden bağımsız, her zaman açık.
  Future<void> _openLetters() async {
    final letters = await AppScope.of(context).content.loadLetters();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TopicScreen(topic: letters.topics.first, pool: letters.items.values.toList()),
      ),
    );
  }

  Future<void> _openParent(LevelContent level) async {
    if (!await showParentGate(context) || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ParentScreen(level: level)));
    if (!mounted) return;
    // "Hepsini aç" ya da profilin öğrendiği dil değişmiş olabilir.
    final levels = AppScope.of(context).content.availableLevels;
    setState(() {
      if (!levels.contains(_level)) _level = levels.first;
      _future = _load(_level);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final profiles = AppScope.of(context).profiles;
    final progress = AppScope.of(context).progress;
    final levels = AppScope.of(context).content.availableLevels;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gap),
          child: FutureBuilder<_LevelView>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('İçerik yüklenemedi:\n${snap.error}'));
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final level = snap.data!.content;
              final levelLocked = snap.data!.locked;
              final pool = level.items.values.toList();
              return ListenableBuilder(
                listenable: Listenable.merge([progress, profiles, AppScope.of(context).words]),
                builder: (context, _) {
                  final topics = level.topics;
                  final allOpen = progress.settings.unlockAll;
                  bool done(Topic t) => t.lessons.every((l) => progress.isCompleted(l.id));
                  // Tema, bir önceki temanın tüm dersleri bitince açılır.
                  bool locked(int i) => levelLocked || (!allOpen && i > 0 && !done(topics[i - 1]));
                  final due = _dueIn(level, progress).length;
                  final myWords = AppScope.of(context).words.topic();
                  return Column(
                    children: [
                      Row(
                        children: [
                          if (profiles.profiles.length > 1) ...[
                            BigButton(
                              emoji: profiles.activeProfile.avatar,
                              size: 64,
                              color: AppColors.islands[3],
                              semanticLabel: 'Profil değiştir',
                              onTap: () => Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const ProfilePickerScreen()),
                                (_) => false,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          StarCounter(stars: progress.totalStars),
                          const Spacer(),
                          if (levels.length > 1)
                            _Arrow('◀️', enabled: _level != levels.first, onTap: () => _switchLevel(-1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Öğrenilen dilin bayrağı (ebeveyn alanından profil başına seçilir).
                                if (LanguagePair.hasChoice) ...[
                                  Emoji(AppScope.of(context).content.pair.flag, size: 36),
                                  const SizedBox(width: 8),
                                ],
                                Text('Seviye $_level', style: text.headlineMedium),
                              ],
                            ),
                          ),
                          if (levels.length > 1)
                            _Arrow('▶️', enabled: _level != levels.last, onTap: () => _switchLevel(1)),
                          const Spacer(),
                          BigButton(
                            emoji: '⚙️',
                            size: 64,
                            color: Colors.grey.shade300,
                            semanticLabel: 'Ebeveyn alanı',
                            onTap: () => _openParent(level),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Center(
                          child: SizedBox(
                            height: 240,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
                              itemCount: topics.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 28),
                              itemBuilder: (context, i) => _TopicIsland(
                                topic: topics[i],
                                color: AppColors.islands[i % AppColors.islands.length],
                                locked: locked(i),
                                done: done(topics[i]),
                                pool: pool,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Mascot(
                              message: levelLocked
                                  ? 'Önce Seviye ${_level - 1}\'i bitir!'
                                  : (due > 0
                                        ? 'Tekrar zamanı! 🔁'
                                        : AppScope.of(context).audio.phrases.welcome),
                            ),
                          ),
                          Badge(
                            isLabelVisible: due > 0,
                            label: Text('$due', style: const TextStyle(fontSize: 16)),
                            largeSize: 28,
                            child: BigButton(
                              emoji: '🔁',
                              color: AppColors.success,
                              semanticLabel: 'Günün tekrarı',
                              onTap: levelLocked ? null : () => _startReview(level),
                            ),
                          ),
                          const SizedBox(width: AppSizes.gap),
                          if (myWords != null) ...[
                            BigButton(
                              emoji: '⭐',
                              color: AppColors.islands[0],
                              semanticLabel: 'Benim kelimelerim',
                              onTap: () => _openMyWords(myWords),
                            ),
                            const SizedBox(width: AppSizes.gap),
                          ],
                          BigButton(
                            emoji: '🔤',
                            color: AppColors.islands[2],
                            semanticLabel: 'Harfler',
                            onTap: _openLetters,
                          ),
                          const SizedBox(width: AppSizes.gap),
                          BigButton(
                            emoji: '📒',
                            color: AppColors.secondary,
                            semanticLabel: 'Çıkartma albümü',
                            onTap: () =>
                                Navigator.of(context)
                                    .push(MaterialPageRoute(builder: (_) => AlbumScreen(topics: topics))),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.emoji, {required this.enabled, required this.onTap});

  final String emoji;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : 0.25,
    child: BigButton(
      emoji: emoji,
      size: 64,
      color: AppColors.islands[2],
      semanticLabel: 'Seviye değiştir',
      onTap: enabled ? onTap : null,
    ),
  );
}

class _TopicIsland extends StatelessWidget {
  const _TopicIsland({
    required this.topic,
    required this.color,
    required this.locked,
    required this.done,
    required this.pool,
  });

  final Topic topic;
  final Color color;
  final bool locked;
  final bool done;
  final List<ContentItem> pool;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Badge(
            isLabelVisible: done,
            label: const Emoji('⭐', size: 30),
            backgroundColor: Colors.transparent,
            largeSize: 36,
            child: BigButton(
              emoji: locked ? '🔒' : topic.icon,
              size: 150,
              color: color,
              semanticLabel: topic.titleSource,
              onTap: locked
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TopicScreen(topic: topic, pool: pool),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text(topic.titleSource, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
