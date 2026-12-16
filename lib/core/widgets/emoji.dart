import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// OpenMoji SVG dosyalarının dizini (tool/sync_openmoji.dart ile doldurulur).
abstract final class EmojiAssets {
  static const _dir = 'assets/images/openmoji/';
  static Set<String> _names = {};

  /// Uygulama açılışında bir kez çağrılır.
  static Future<void> load() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _names = {
        for (final a in manifest.listAssets())
          if (a.startsWith(_dir)) a.substring(_dir.length).replaceAll('.svg', ''),
      };
    } catch (e) {
      debugPrint('Emoji dizini yüklenemedi: $e');
    }
  }

  /// "❤️" → assets/images/openmoji/2764.svg (yoksa null: sistem emojisi kullanılır).
  static String? pathFor(String emoji) {
    final codes = [for (final r in emoji.runes) r.toRadixString(16).toUpperCase().padLeft(4, '0')];
    final full = codes.join('-');
    if (_names.contains(full)) return '$_dir$full.svg';
    final noVs = codes.where((c) => c != 'FE0F').join('-');
    if (_names.contains(noVs)) return '$_dir$noVs.svg';
    return null;
  }
}

/// Emojiyi her cihazda aynı görünen OpenMoji çizimi olarak gösterir;
/// çizim yoksa (ör. "🍎🍎🍎" gibi birleşik ifadeler) sistem emojisine düşer.
class Emoji extends StatelessWidget {
  const Emoji(this.emoji, {super.key, this.size = 48});

  final String emoji;
  final double size;

  /// Kişisel kelimelerde emoji yerine fotoğraf: `file:` + dosya yolu.
  static const photoPrefix = 'file:';

  @override
  Widget build(BuildContext context) {
    if (emoji.startsWith(photoPrefix)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.18),
        child: Image.file(
          File(emoji.substring(photoPrefix.length)),
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          errorBuilder: (_, _, _) => Text('🖼️', style: TextStyle(fontSize: size * 0.85)),
        ),
      );
    }
    final path = EmojiAssets.pathFor(emoji);
    if (path == null) {
      return Text(emoji, style: TextStyle(fontSize: size * 0.85, height: 1.15));
    }
    return SvgPicture.asset(path, width: size, height: size, semanticsLabel: emoji);
  }
}
