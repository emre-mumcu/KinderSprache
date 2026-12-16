import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/storage/custom_words.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/emoji.dart';

/// Ebeveyn alanı: kişisel kelimeleri ekleme / düzenleme / silme.
class CustomWordsScreen extends StatelessWidget {
  const CustomWordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).words;
    return Scaffold(
      appBar: AppBar(title: const Text('Kişisel kelimeler')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Kelime ekle'),
        onPressed: () => _edit(context, store),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final words = store.words;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Text(
                'Çocuğunuzun hayatından kelimeler ekleyin: öğretmeninin adı, okul çantası, '
                'sınıfındaki eşyalar, bu hafta okulda işlenen kelimeler… '
                'En az ${CustomWordStore.minWords} kelime olunca ana ekranda ⭐ düğmesi çıkar. '
                'İsimlerde der/die/das seçerseniz kart o renkte gösterilir.\n\n'
                'Fotoğraflar ve kelimeler yalnızca bu cihazda saklanır. '
                'Sesinizi eklemek için: Ebeveyn alanı → Kendi sesiniz → Benim kelimelerim.',
              ),
              const SizedBox(height: 12),
              if (words.isEmpty) const Center(child: Text('Henüz kelime yok.')),
              for (final w in words)
                Card(
                  child: ListTile(
                    leading: Emoji(store.itemFor(w).emoji, size: 48),
                    title: Text(w.target),
                    subtitle: Text(w.source),
                    onTap: () => _edit(context, store, w),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Sil',
                      onPressed: () => _remove(context, store, w),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _remove(BuildContext context, CustomWordStore store, CustomWord w) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('"${w.target}" silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok ?? false) await store.remove(w.id);
  }

  Future<void> _edit(BuildContext context, CustomWordStore store, [CustomWord? w]) async {
    final result = await showDialog<CustomWord>(
      context: context,
      builder: (_) => _WordDialog(store: store, word: w),
    );
    if (result != null) await store.save(result);
  }
}

class _WordDialog extends StatefulWidget {
  const _WordDialog({required this.store, this.word});

  final CustomWordStore store;
  final CustomWord? word;

  @override
  State<_WordDialog> createState() => _WordDialogState();
}

class _WordDialogState extends State<_WordDialog> {
  late final String _id = widget.word?.id ?? widget.store.newId();
  late final _target = TextEditingController(text: widget.word?.target ?? '');
  late final _source = TextEditingController(text: widget.word?.source ?? '');
  late final _emoji = TextEditingController(text: widget.word?.emoji ?? '');
  late String? _article = widget.word?.article;
  late String? _photo = widget.word?.photo;
  final _picker = ImagePicker();
  bool _busy = false;

  @override
  void dispose() {
    _target.dispose();
    _source.dispose();
    _emoji.dispose();
    super.dispose();
  }

  /// "die Brotdose" yazılırsa artikel kendiliğinden seçilir.
  void _guessArticle(String text) {
    final first = text.trim().split(' ').first.toLowerCase();
    if (['der', 'die', 'das'].contains(first) && _article != first) setState(() => _article = first);
  }

  Future<void> _pick(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final file = await _picker.pickImage(source: source, maxWidth: 800, maxHeight: 800, imageQuality: 85);
      if (file != null) {
        final name = await widget.store.importPhoto(file.path, _id);
        if (name != null) setState(() => _photo = name);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fotoğraf alınamadı: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  CustomWord get _draft => CustomWord(
    id: _id,
    target: _target.text.trim(),
    source: _source.text.trim(),
    article: _article,
    emoji: _emoji.text.trim().isEmpty ? null : _emoji.text.trim(),
    photo: _photo,
  );

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final canCamera = store.photosSupported && _picker.supportsImageSource(ImageSource.camera);
    return AlertDialog(
      title: Text(widget.word == null ? 'Yeni kelime' : 'Kelimeyi düzenle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _target,
              decoration: const InputDecoration(labelText: 'Almanca (ör. die Brotdose, Frau Weber)'),
              onChanged: _guessArticle,
            ),
            TextField(
              controller: _source,
              decoration: const InputDecoration(labelText: 'Türkçe anlamı (ör. beslenme kutusu)'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final a in [null, 'der', 'die', 'das'])
                  ChoiceChip(
                    label: Text(a ?? 'artikel yok'),
                    selected: _article == a,
                    selectedColor: AppColors.article(a)?.withValues(alpha: 0.3),
                    onSelected: (_) => setState(() => _article = a),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Emoji(store.itemFor(_draft).emoji, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (canCamera)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.photo_camera),
                          label: const Text('Kamera'),
                          onPressed: _busy ? null : () => _pick(ImageSource.camera),
                        ),
                      if (store.photosSupported)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.photo),
                          label: const Text('Galeri'),
                          onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                        ),
                      if (_photo != null)
                        TextButton(
                          onPressed: () => setState(() => _photo = null),
                          child: const Text('Fotoğrafı kaldır'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (_photo == null)
              TextField(
                controller: _emoji,
                decoration: const InputDecoration(labelText: 'ya da bir emoji (ör. 🎒)'),
                onChanged: (_) => setState(() {}),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            // İptalde yeni seçilmiş ama kaydedilmemiş fotoğrafı bırakma.
            if (_photo != widget.word?.photo) widget.store.discardPhoto(_photo);
            Navigator.pop(context);
          },
          child: const Text('Vazgeç'),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_target, _source]),
          builder: (context, _) => FilledButton(
            onPressed: _target.text.trim().isEmpty || _source.text.trim().isEmpty || _busy
                ? null
                : () => Navigator.pop(context, _draft),
            child: const Text('Kaydet'),
          ),
        ),
      ],
    );
  }
}
