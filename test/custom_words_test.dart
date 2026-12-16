import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/core/storage/custom_words.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Kişisel kelimeler: 4 kelimeden itibaren tema, dersler en az 4 kelime', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await CustomWordStore.load();
    Future<void> add(int n) async {
      for (var i = 0; i < n; i++) {
        await store.save(
          CustomWord(id: 'w${store.words.length}', target: 'Wort ${store.words.length}', source: 'kelime'),
        );
      }
    }

    await add(3);
    expect(store.topic(), isNull); // Dinle-Seç için en az 4 gerekir
    await add(4); // toplam 7 → 6 + 1 değil, tek ders (7)
    expect(store.topic()!.lessons.map((l) => l.items.length), [7]);
    await add(3); // toplam 10 → 6 + 4
    expect(store.topic()!.lessons.map((l) => l.items.length), [6, 4]);
    expect(store.topic()!.lessons.first.items.first.id, 'mine_w0');
  });
}
