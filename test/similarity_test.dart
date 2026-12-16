import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/core/speech/similarity.dart';

void main() {
  test('Normalleştirme: noktalama, büyük harf ve artikel atılır', () {
    expect(normalizeSpeech('Mach das Buch auf!'), 'mach buch auf');
    expect(normalizeSpeech('Ich weiß es nicht.'), 'ich weiss es nicht');
  });

  test('Esnek eşleşme', () {
    expect(similarity('Hallo!', 'hallo'), 1.0);
    expect(similarity('Setz dich!', 'setzt dich'), greaterThanOrEqualTo(0.6));
    expect(similarity('Ich habe Durst.', 'Banane'), lessThan(0.4));
    expect(bestSimilarity('Danke!', ['tanke', 'danke']), 1.0);
    expect(bestSimilarity('Danke!', []), 0);
  });
}
