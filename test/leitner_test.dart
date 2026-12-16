import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/core/storage/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Leitner: doğru → üst kutu (ileri tarih), yanlış → kutu 1', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await ProgressStore.load();
    await p.recordItems({'a': true, 'b': false});
    expect(p.seenCount, 2);
    expect(p.dueItems(), isEmpty); // ikisi de en erken yarın
    await p.recordItems({'a': true});
    expect(p.learnedCount, 1); // a: kutu 3
    await p.recordItems({'a': false});
    expect(p.learnedCount, 0);
    expect(p.seenItemsByWeakness().length, 2);
  });
}
