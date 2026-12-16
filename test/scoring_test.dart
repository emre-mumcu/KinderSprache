import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/features/lesson/activity.dart';

void main() {
  test('Yıldız puanı: en az 1, en çok 3', () {
    expect(starsForScore(0, 0), 3); // puanlanmayan ders (yalnızca kartlar)
    expect(starsForScore(0, 12), 1);
    expect(starsForScore(6, 12), 2);
    expect(starsForScore(11, 12), 3);
  });
}
