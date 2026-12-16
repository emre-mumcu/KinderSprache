import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/content/models.dart';

/// Tüm içerik JSON dosyalarının ayrıştırılabildiğini ve id'lerin benzersiz olduğunu doğrular.
void main() {
  final files = Directory('assets/content')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .toList();

  test("Öğe id'leri seviyeler arasında benzersiz (aralıklı tekrar anahtarı)", () {
    final seen = <String, String>{};
    for (final file in files) {
      final level = LevelContent.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
      for (final id in level.items.keys) {
        expect(seen[id], isNull, reason: '$id hem ${seen[id]} hem ${file.path} içinde');
        seen[id] = file.path;
      }
    }
  });

  for (final file in files) {
    test('İçerik geçerli: ${file.path}', () {
      final level = LevelContent.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
      final ids = <String>{};
      expect(level.topics, isNotEmpty);
      for (final t in level.topics) {
        expect(ids.add('topic:${t.id}'), isTrue, reason: 'Tekrarlı tema id: ${t.id}');
        for (final l in t.lessons) {
          expect(ids.add('lesson:${l.id}'), isTrue, reason: 'Tekrarlı ders id: ${l.id}');
          expect(l.items.length, greaterThanOrEqualTo(4), reason: '${l.id}: Dinle-Seç için en az 4 öğe');
          final emojis = l.items.map((i) => i.emoji).toSet();
          expect(emojis.length, l.items.length, reason: '${l.id}: ders içinde aynı emoji iki kez');
          for (final i in l.items) {
            expect(ids.add('item:${i.id}'), isTrue, reason: 'Tekrarlı öğe id: ${i.id}');
            expect(i.target.trim(), isNotEmpty);
            expect(i.source.trim(), isNotEmpty);
            expect(i.emoji.trim(), isNotEmpty);
            if (i.article != null) expect(['der', 'die', 'das'], contains(i.article));
          }
        }
      }
    });
  }
}
