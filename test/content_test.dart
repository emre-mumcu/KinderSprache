import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/content/language_pairs.dart';
import 'package:kindersprache/content/models.dart';
import 'package:kindersprache/features/lesson/activities/gap_fill_activity.dart';

/// Tüm içerik JSON dosyalarının ayrıştırılabildiğini ve id'lerin benzersiz olduğunu doğrular.
void main() {
  final files = Directory('assets/content')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .toList();

  // Her dil çiftinin ilerlemesi ayrı saklandığından benzersizlik dil çifti içinde aranır.
  test("Öğe id'leri bir dil çiftinin seviyeleri arasında benzersiz (aralıklı tekrar anahtarı)", () {
    final seen = <String, String>{};
    for (final file in files) {
      final pair = file.parent.path;
      final level = LevelContent.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
      for (final id in level.items.keys) {
        final key = '$pair/$id';
        expect(seen[key], isNull, reason: '$id hem ${seen[key]} hem ${file.path} içinde');
        seen[key] = file.path;
      }
    }
  });

  test('Her dil çiftinin klasöründe tanımlı seviyelerin dosyası var', () {
    for (final lp in LanguagePair.all) {
      for (final n in lp.levels) {
        expect(
          File('assets/content/${lp.id}/level_$n.json').existsSync(),
          isTrue,
          reason: '${lp.id} seviye $n',
        );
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
          for (final letter in l.letters) {
            expect(
              l.wordsFor(letter).length,
              greaterThanOrEqualTo(2),
              reason: '${l.id}: ${letter.upper} için en az 2 kelime',
            );
            expect(letter.say, startsWith(letter.upper));
          }
          final emojis = l.items.map((i) => i.emoji).toSet();
          expect(emojis.length, l.items.length, reason: '${l.id}: ders içinde aynı emoji iki kez');
          for (final i in l.items) {
            expect(ids.add('item:${i.id}'), isTrue, reason: 'Tekrarlı öğe id: ${i.id}');
            expect(i.target.trim(), isNotEmpty);
            expect(i.source.trim(), isNotEmpty);
            expect(i.emoji.trim(), isNotEmpty);
            if (i.syllables != null) expect(i.syllableList.join(), i.target, reason: '${i.id}: hece yazımı');
            if (i.article != null) expect(['der', 'die', 'das'], contains(i.article));
            if (i.gap != null) {
              final words = i.target.split(' ').map(GapFillActivity.core);
              expect(words, contains(i.gap), reason: '${i.id}: boşluk kelimesi cümlede yok');
              expect(i.gapOptions.length, greaterThanOrEqualTo(2), reason: '${i.id}: en az 2 yanlış seçenek');
              expect(i.gapOptions, isNot(contains(i.gap)), reason: '${i.id}: doğru cevap seçeneklerde');
            }
          }
        }
      }
    });
  }
}
